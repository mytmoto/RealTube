package com.liskovsoft.smartyoutubetv2.common.utils;

import android.content.Context;
import android.content.SharedPreferences;
import android.os.Handler;
import android.os.Looper;
import android.widget.Toast;

import com.liskovsoft.mediaserviceinterfaces.data.MediaItem;
import com.liskovsoft.sharedutils.helpers.MessageHelpers;
import com.liskovsoft.sharedutils.prefs.GlobalPreferences;
import com.liskovsoft.smartyoutubetv2.common.app.models.data.Video;
import com.liskovsoft.smartyoutubetv2.common.app.models.data.VideoGroup;
import com.liskovsoft.smartyoutubetv2.common.app.models.playback.controllers.VideoLoaderController;
import com.liskovsoft.smartyoutubetv2.common.app.models.playback.ui.OptionCallback;
import com.liskovsoft.smartyoutubetv2.common.app.models.playback.ui.OptionItem;
import com.liskovsoft.smartyoutubetv2.common.app.models.playback.ui.UiOptionItem;
import com.liskovsoft.smartyoutubetv2.common.app.presenters.AppDialogPresenter;
import com.liskovsoft.smartyoutubetv2.common.app.presenters.PlaybackPresenter;
import com.liskovsoft.smartyoutubetv2.common.app.presenters.dialogs.menu.VideoMenuPresenter;
import com.liskovsoft.youtubeapi.service.YouTubeServiceManager;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.LinkedBlockingDeque;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.ThreadFactory;
import java.util.concurrent.TimeUnit;

/**
 * RealTube: hides (or tags) AI-generated YouTube content.
 *
 * Hooks in SmartTube call: isEnabled(), isAiContent(Video[, VideoGroup]), onVideoLoaded(Video),
 * appendMarkButton(dialog, video, callback) and addOption(settingsList).
 */
public class AiFilter implements OptionCallback {
    static final String PREFS = "ai_content_filter";
    public static final String TAG = "AI? \u00b7 ";
    static final long DAY = 24L * 60 * 60 * 1000;
    static final long LIST_MAX_AGE = 12L * 60 * 60 * 1000;

    // settings
    static volatile boolean sWelcomeQueued;
    static volatile boolean sLoaded, sKeywords, sLists, sProbable, sHideProbable, sLabel, sComments, sUploads, sPrecheck, sShorts, sKeepSubs, sTellYouTube, sShare;

    // lists
    static volatile AiNet.ChannelSet sConfirmed = new AiNet.ChannelSet();
    static volatile AiNet.ChannelSet sProbableSet = new AiNet.ChannelSet();
    static volatile AiNet.ChannelSet sAllowGlobal = new AiNet.ChannelSet();
    static volatile boolean sListsStarted;

    // user data: "channelId\tname[\treason]" entries
    static volatile Set<String> sMarked = new HashSet<String>();      // user marked as AI -> hide
    static volatile Set<String> sNotAi = new HashSet<String>();       // user said Not AI -> always show
    static volatile Set<String> sAuto = new HashSet<String>();        // detected (YouTube label / description) -> hide
    static volatile Set<String> sFlagged = new HashSet<String>();     // suspicious (comments / uploads) -> probable tier
    static volatile Set<String> sMarkedVideos = new HashSet<String>();
    static volatile Set<String> sSubs = new HashSet<String>();
    static volatile Set<String> sTold = new HashSet<String>();
    static volatile Set<String> sAsked = new HashSet<String>();        // channels already sent to the AI checker
    static final LinkedBlockingDeque<Video> sScoreQueue = new LinkedBlockingDeque<Video>(200);
    static volatile boolean sScoreWorker;         // channels already sent to YouTube as "Don't recommend"
    static final Object TOLD_LOCK = new Object();
    static volatile long sToldWindow;
    static volatile int sToldInWindow;

    // recently hidden: key -> "name\treason"
    static final LinkedHashMap<String, String> sRecent = new LinkedHashMap<String, String>();
    static volatile int sHiddenCount;
    static volatile long sRecentSavedAt;

    // play-time / background checks
    static volatile String sLastChecked;
    static final Map<String, Long> sChannelChecked = new HashMap<String, Long>();
    static final Set<String> sQueued = new HashSet<String>();
    static final LinkedBlockingDeque<Video> sQueue = new LinkedBlockingDeque<Video>(40);
    static volatile boolean sWorkerStarted;
    static final Handler sMain = new Handler(Looper.getMainLooper());

    // one low-priority background thread for all network and list work, so the UI never competes with it
    static final ScheduledExecutorService sBg = Executors.newSingleThreadScheduledExecutor(new ThreadFactory() {
        @Override
        public Thread newThread(Runnable r) {
            Thread t = new Thread(r, "RealTube-AI");
            t.setDaemon(true);
            t.setPriority(Thread.MIN_PRIORITY);
            return t;
        }
    });

    static void bg(Runnable r) {
        try {
            sBg.execute(r);
        } catch (Throwable ignored) {
        }
    }

    static void bgLater(Runnable r, long ms) {
        try {
            sBg.schedule(r, ms, TimeUnit.MILLISECONDS);
        } catch (Throwable ignored) {
        }
    }

    // verdict cache: videoId -> {generation, verdict}; generation changes whenever settings, lists or marks change
    static volatile int sGen;
    static final int V_SHOW = 0, V_HIDE = 1, V_TAG = 2;
    static final LinkedHashMap<String, int[]> sVerdicts = new LinkedHashMap<String, int[]>(512, 0.75f, true) {
        @Override
        protected boolean removeEldestEntry(Map.Entry<String, int[]> e) {
            return size() > 5000;
        }
    };

    static void changed() {
        sGen++;
    }

    // ===================== diagnostics (Filter status screen) =====================
    static volatile int sChecked, sNoId, sHiddenNow, sByName;
    /** Names of listed channels seen once with their ID: catches later tiles from them that arrive without an ID. */
    static volatile Set<String> sLearned = new HashSet<String>();
    static volatile long sLearnedSavedAt;

    static void learnName(String name) {
        String k = AiNet.loose(name);
        if (k == null || sLearned.contains(k)) return;
        Set<String> s = new HashSet<String>(sLearned);
        s.add(k);
        sLearned = s;
        long now = System.currentTimeMillis();
        if (now - sLearnedSavedAt > 60000) {
            sLearnedSavedAt = now;
            saveSet("learned_names", s);
        }
    }
    static volatile long sListsAt;
    static volatile String sListInfo = "not loaded yet";
    static final java.util.LinkedList<String> sTrace = new java.util.LinkedList<String>();

    static void trace(String msg) {
        try {
            String t = new java.text.SimpleDateFormat("HH:mm:ss", java.util.Locale.US).format(new java.util.Date());
            synchronized (sTrace) {
                sTrace.addFirst(t + "  " + msg);
                while (sTrace.size() > 25) sTrace.removeLast();
            }
        } catch (Throwable ignored) {
        }
    }

    static String err(Throwable t) {
        String m = t.getMessage();
        return t.getClass().getSimpleName() + (m == null ? "" : ": " + (m.length() > 120 ? m.substring(0, 120) : m));
    }

    private final String mKey;

    public AiFilter(String key) {
        mKey = key;
    }

    // ===================== prefs =====================

    static Context ctx() {
        return GlobalPreferences.context();
    }

    static SharedPreferences prefs() {
        Context c = ctx();
        return c == null ? null : c.getSharedPreferences(PREFS, 0);
    }

    static Set<String> copy(Set<String> s) {
        return s == null ? new HashSet<String>() : new HashSet<String>(s);
    }

    static void load() {
        if (!sLoaded) loadSlow();
    }

    static synchronized void loadSlow() {
        if (sLoaded) return;
        SharedPreferences p = prefs();
        if (p == null) return;
        sKeywords = p.getBoolean("hide_ai_content", true);
        sLists = p.getBoolean("ai_lists", true);
        sProbable = p.getBoolean("ai_warn", true);
        sHideProbable = p.getBoolean("ai_hide_probable", false);
        sLabel = p.getBoolean("ai_label", true);
        sComments = p.getBoolean("ai_comments", true);
        sUploads = p.getBoolean("ai_uploads", true);
        if (!p.getBoolean("perf_v4", false)) {        // 32.99.4: background feed check off (too heavy for TV boxes)
            p.edit().putBoolean("ai_precheck", false).putBoolean("perf_v4", true).apply();
        }
        sPrecheck = p.getBoolean("ai_precheck", false);
        sShorts = p.getBoolean("ai_shorts", false);
        sKeepSubs = p.getBoolean("ai_keep_subs", true);
        sTellYouTube = p.getBoolean("ai_tell_youtube", true);
        sShare = p.getBoolean("ai_share", false);
        sAsked = copy(p.getStringSet("asked_checker", null));
        sTold = copy(p.getStringSet("told_youtube", null));
        sMarked = copy(p.getStringSet("marked", null));
        sLearned = copy(p.getStringSet("learned_names", null));
        sNotAi = copy(p.getStringSet("not_ai", null));
        sAuto = copy(p.getStringSet("auto", null));
        sFlagged = copy(p.getStringSet("flagged", null));
        sMarkedVideos = copy(p.getStringSet("marked_videos", null));
        sSubs = copy(p.getStringSet("subs", null));
        sHiddenCount = p.getInt("hidden_count", 0);
        String recent = p.getString("recent", "");
        synchronized (sRecent) {
            for (String line : recent.split("\n")) {
                int t = line.indexOf('\u0001');
                if (t > 0) sRecent.put(line.substring(0, t), line.substring(t + 1));
            }
        }
        sLoaded = true;
    }

    static void saveSet(String key, Set<String> value) {
        if (!"told_youtube".equals(key) && !"subs".equals(key)) changed();
        SharedPreferences p = prefs();
        if (p != null) p.edit().putStringSet(key, new HashSet<String>(value)).apply();
    }

    static void saveBool(String key, boolean value) {
        changed();
        SharedPreferences p = prefs();
        if (p != null) p.edit().putBoolean(key, value).apply();
    }

    static String entry(String id, String name, String reason) {
        return (id == null ? "" : id) + "\t" + (name == null ? "" : name) + (reason == null ? "" : "\t" + reason);
    }

    /** Finds an entry for this channel in a set of "id\tname[\treason]" lines; returns the line or null. */
    static String find(Set<String> set, String id, String name) {
        String k = AiNet.loose(name);
        for (String e : set) {
            String[] f = e.split("\t", -1);
            if (id != null && id.length() > 0 && id.equals(f[0])) return e;
            if (k != null && f.length > 1 && k.equals(AiNet.loose(f[1]))) return e;
        }
        return null;
    }

    static Set<String> without(Set<String> set, String id, String name) {
        Set<String> out = new HashSet<String>(set);
        String e;
        while ((e = find(out, id, name)) != null) out.remove(e);
        return out;
    }

    static String reasonOf(String e) {
        String[] f = e.split("\t", -1);
        return f.length > 2 ? f[2] : null;
    }

    // ===================== hooks =====================

    /** True when any filter is on (cheap; used by SmartTube's autoplay hook). */
    public static boolean isEnabled() {
        load();
        return sKeywords || sLists || sProbable || sShorts || sComments || sUploads || sLabel || sPrecheck
                || !sMarked.isEmpty() || !sAuto.isEmpty() || !sMarkedVideos.isEmpty();
    }

    public static boolean isAiContent(Video v) {
        return isAiContent(v, null);
    }

    /** Called for every video added to a row. True = hide it. May tag the title instead of hiding. Cached per video. */
    public static boolean isAiContent(Video v, VideoGroup group) {
        try {
            if (v == null || v.isChapter) return false;
            maybeWelcome();
            if (!isEnabled()) return false;
            String vid = v.videoId;
            if (vid != null) {
                int[] c;
                synchronized (sVerdicts) {
                    c = sVerdicts.get(vid);
                }
                if (c != null && c[0] == sGen) {
                    if (c[1] == V_TAG) tag(v);
                    return c[1] == V_HIDE;
                }
            }
            int gen = sGen;
            sChecked++;
            if (v.channelId == null) sNoId++;
            boolean hidden = decide(v, group);
            if (hidden) sHiddenNow++;
            if (vid != null) {
                int verdict = hidden ? V_HIDE : (v.title != null && v.title.startsWith(TAG) ? V_TAG : V_SHOW);
                synchronized (sVerdicts) {
                    sVerdicts.put(vid, new int[]{gen, verdict});
                }
            }
            return hidden;
        } catch (Throwable t) {
            trace("filter error: " + err(t));
        }
        return false;
    }

    static boolean decide(Video v, VideoGroup group) {
        try {
            int type = -1;
            if (group != null) {
                try {
                    type = group.getType();
                } catch (Throwable ignored) {
                }
            }
            String id = v.channelId;
            String name = v.getAuthor();
            if (type == 4 && id != null && !sSubs.contains(id)) learnSubscription(id);
            boolean sub = v.isSubscribed || (id != null && sSubs.contains(id));

            if (isAllowed(id, name)) return false;
            if (v.videoId != null && sMarkedVideos.contains(v.videoId)) return hide(v, "you marked this video as AI");
            if (find(sMarked, id, name) != null) return hide(v, "you marked this channel as AI");
            if (sKeepSubs && sub) return false;
            String auto = find(sAuto, id, name);
            if (auto != null) return hide(v, reasonOf(auto) != null ? reasonOf(auto) : "detected as AI");
            if (sKeywords && keywordMatch(v)) return hide(v, "AI words in the title or channel name");
            if (sLists || sProbable) ensureLists();
            if (sLists && id != null && sConfirmed.ids.contains(id)) {
                learnName(name);
                return hide(v, "on a community AI list");
            }
            if (sLists && id == null && name != null && (sConfirmed.matches(null, name) || sLearned.contains(AiNet.loose(name)))) {
                sByName++;
                return hide(v, "on a community AI list (matched by name)");
            }

            String probable = null;
            if (sProbable && sProbableSet.matches(id, name)) probable = "probably AI (community lists and reports)";
            if (probable == null) {
                String f = find(sFlagged, id, name);
                if (f != null) probable = reasonOf(f) != null ? reasonOf(f) : "looks like AI";
            }
            if (probable != null) {
                if (sHideProbable) return hide(v, probable);
                tag(v);
                return false;
            }
            if (sShorts && !sub && (v.isShorts || isShortsGroup(group) || type == 15)) {
                hide(v, "a Short from a channel you don't follow");
                return true;   // not AI, so don't tell YouTube anything
            }
            if (sPrecheck && (type == 0 || type == 2 || type == 9 || type == 14 || type == 15 || type == 1)) queuePrecheck(v);
            if (sShare && !sub && id != null && !sAsked.contains(id)) queueChecker(v);
        } catch (Throwable t) {
            trace("decide error: " + err(t));
        }
        return false;
    }

    static boolean isShortsGroup(VideoGroup g) {
        try {
            return g != null && g.isShorts();
        } catch (Throwable t) {
            return false;
        }
    }

    static boolean isAllowed(String id, String name) {
        if (find(sNotAi, id, name) != null) return true;
        return id != null && sAllowGlobal.ids.contains(id);
    }

    static void learnSubscription(String id) {
        Set<String> s = new HashSet<String>(sSubs);
        s.add(id);
        sSubs = s;
        saveSet("subs", s);
        changed();
    }

    static boolean keywordMatch(Video v) {
        String text = v.title + " \n " + v.deArrowTitle + " \n " + v.description + " \n " + v.secondTitle;
        if (AiNet.TEXT.matcher(text).find()) return true;
        return v.author != null && AiNet.AUTHOR.matcher(v.author.trim()).find();
    }

    static void tag(Video v) {
        if (v.title != null && !v.title.startsWith(TAG)) v.title = TAG + v.title;
        if (v.deArrowTitle != null && !v.deArrowTitle.startsWith(TAG)) v.deArrowTitle = TAG + v.deArrowTitle;
    }

    static void untag(Video v) {
        if (v.title != null && v.title.startsWith(TAG)) v.title = v.title.substring(TAG.length());
        if (v.deArrowTitle != null && v.deArrowTitle.startsWith(TAG)) v.deArrowTitle = v.deArrowTitle.substring(TAG.length());
    }

    static boolean hide(Video v, String reason) {
        if (!reason.startsWith("a Short")) dontRecommend(v);
        String name = v.getAuthor();
        String key = v.channelId != null ? v.channelId : (name != null ? name : v.videoId);
        if (key != null) {
            synchronized (sRecent) {
                boolean fresh = !sRecent.containsKey(key);
                sRecent.remove(key);
                sRecent.put(key, (name == null ? "?" : name) + "\t" + reason);
                while (sRecent.size() > 40) {
                    Iterator<String> it = sRecent.keySet().iterator();
                    it.next();
                    it.remove();
                }
                if (fresh) sHiddenCount++;
            }
            long now = System.currentTimeMillis();
            if (now - sRecentSavedAt > 30000) {
                sRecentSavedAt = now;
                bg(new Runnable() {
                    @Override
                    public void run() {
                        saveRecent();
                    }
                });
            }
        }
        return true;
    }

    static void saveRecent() {
        StringBuilder b = new StringBuilder();
        synchronized (sRecent) {
            for (Map.Entry<String, String> e : sRecent.entrySet()) b.append(e.getKey()).append('\u0001').append(e.getValue()).append('\n');
        }
        SharedPreferences p = prefs();
        if (p != null) p.edit().putString("recent", b.toString()).putInt("hidden_count", sHiddenCount).apply();
    }

    // ===================== lists =====================

    static void ensureLists() {
        if (sListsStarted) return;
        sListsStarted = true;
        bg(new Runnable() {
            @Override
            public void run() {
                loadLists();
            }
        });
    }

    static File cache(String name) {
        Context c = ctx();
        return c == null ? null : new File(c.getFilesDir(), name);
    }

    static String readFile(File f) {
        try {
            if (f == null || !f.exists()) return null;
            return AiNet.read(new FileInputStream(f));
        } catch (Throwable t) {
            return null;
        }
    }

    static void writeFile(File f, String s) {
        try {
            FileOutputStream o = new FileOutputStream(f);
            o.write(s.getBytes("UTF-8"));
            o.close();
        } catch (Throwable ignored) {
        }
    }

    /** Loads one tier from cache, refreshing from GitHub every 12 hours. */
    static AiNet.ChannelSet loadTier(String file, String[] urls) {
        File f = cache(file);
        String text = readFile(f);
        if (f != null && (text == null || System.currentTimeMillis() - f.lastModified() > LIST_MAX_AGE)) {
            String fresh = AiNet.download(urls);
            trace(file + ": " + (fresh == null ? "download failed (" + AiNet.sLastDownloadError + ")" : "downloaded " + fresh.length() / 1024 + " KB") + (text != null ? ", have cached copy" : ""));
            if (fresh != null && (fresh.length() > 200 || text == null)) {
                writeFile(f, fresh);
                text = fresh;
            }
        }
        AiNet.ChannelSet set = new AiNet.ChannelSet();
        AiNet.parseInto(text, set);
        return set;
    }

    static void loadLists() {
        try {
            trace("loading lists");
            sAllowGlobal = loadTier("ai_allow.txt", AiNet.ALLOW_LISTS);
            if (sLists) sConfirmed = loadTier("ai_channels.txt", AiNet.CONFIRMED_LISTS);
            if (sProbable) sProbableSet = loadTier("ai_probable.txt", AiNet.PROBABLE_LISTS);
            sListsAt = System.currentTimeMillis();
            sListInfo = sConfirmed.ids.size() + " confirmed + " + sProbableSet.ids.size() + " probable channels, " + sAllowGlobal.ids.size() + " allowed";
            trace("lists loaded: " + sListInfo);
        } catch (Throwable t) {
            sListInfo = "failed: " + err(t);
            trace("list error: " + err(t));
        }
        changed();
    }

    /** Re-reads lists after a setting changes (forces a download when asked). */
    static void reloadLists(boolean forceDownload) {
        if (forceDownload) {
            for (String n : new String[]{"ai_channels.txt", "ai_probable.txt", "ai_allow.txt"}) {
                File f = cache(n);
                if (f != null && f.exists()) f.setLastModified(0);
            }
        }
        sListsStarted = false;
        ensureLists();
    }

    // ===================== play-time checks =====================

    public static void onVideoLoaded(final Video v) {
        try {
            load();
            if (v == null || v.videoId == null || v.isChapter) return;
            if (!(sLabel || sComments || sUploads)) return;
            if (!v.videoId.equals(sLastChecked)) trace("playing: " + v.getAuthor() + " (channel id " + (v.channelId == null ? "unknown" : "known") + ")");
            if (v.videoId.equals(sLastChecked)) return;
            sLastChecked = v.videoId;
            if (isAllowed(v.channelId, v.getAuthor())) {
                trace("skip check: on Not AI / allow list");
                return;
            }
            if (sKeepSubs && (v.isSubscribed || (v.channelId != null && sSubs.contains(v.channelId)))) {
                trace("skip check: subscribed channel");
                return;
            }
            bgLater(new Runnable() {
                @Override
                public void run() {
                    if (stillPlaying(v)) checkPlaying(v);
                    else trace("skip check: video no longer playing");
                }
            }, 10000);   // let playback settle first
        } catch (Throwable ignored) {
        }
    }

    static void checkPlaying(final Video v) {
        try {
            if ((sLists || sProbable) && sConfirmed.isEmpty()) loadLists();
            String page = AiNet.get(AiNet.watchUrl(v.videoId));
            String owner = AiNet.ownerChannelId(page);
            trace("watch page " + page.length() / 1024 + " KB, owner " + (owner == null ? "not found" : owner) + ", on list: " + (owner != null && sConfirmed.ids.contains(owner)) + ", lists " + sConfirmed.ids.size());
            if (v.channelId == null) v.channelId = owner;
            String strong = null;
            if (sLabel) {
                strong = AiNet.youtubeLabel(page);
                if (strong == null && AiNet.descriptionSaysAi(page)) strong = "the description says it was made with AI";
                if (strong == null && sLists && (sConfirmed.ids.contains(AiNet.ownerChannelId(page)) || sConfirmed.hasHandle(AiNet.ownerHandle(page)))) {
                    strong = "on a community AI list";
                    learnName(v.getAuthor());
                }
            }
            if (strong != null) {
                trace("hiding " + v.getAuthor() + ": " + strong);
                remember("auto", v, strong);
                onMain(v, strong, true);
                return;
            }
            String soft = null;
            if (sComments) {
                List<String> comments = AiNet.fetchComments(page);
                int n = AiNet.countComplaints(comments);
                if (AiNet.commentsSayAi(n, comments.size())) soft = n + " viewer comments say it's AI";
            }
            if (soft == null && sUploads && v.channelId != null && !AiNet.ownerVerified(page) && shouldCheckChannel(v.channelId)) {
                soft = AiNet.massUpload(AiNet.channelFeed(v.channelId));   // small RSS feed, not the big channel page
            }
            if (soft != null) {
                remember("flagged", v, soft);
                onMain(v, soft, sHideProbable);
            }
            if (soft == null) trace("play check: nothing found for " + v.getAuthor());
        } catch (Throwable t) {
            trace("play check error: " + err(t));
        }
    }

    static boolean stillPlaying(Video v) {
        try {
            Context c = ctx();
            if (c == null) return false;
            Video now = PlaybackPresenter.instance(c).getVideo();
            return now != null && v.videoId != null && v.videoId.equals(now.videoId);
        } catch (Throwable t) {
            return true;
        }
    }

    static boolean shouldCheckChannel(String id) {
        synchronized (sChannelChecked) {
            Long t = sChannelChecked.get(id);
            long now = System.currentTimeMillis();
            if (t != null && now - t < 7 * DAY) return false;
            sChannelChecked.put(id, now);
            return true;
        }
    }

    /** Stores a channel in the "auto" (hide) or "flagged" (probable) set with its reason. */
    static void remember(String key, Video v, String reason) {
        String name = v.getAuthor();
        if ("auto".equals(key)) {
            if (find(sAuto, v.channelId, name) != null) return;
            Set<String> s = new HashSet<String>(sAuto);
            s.add(entry(v.channelId, name, reason));
            sAuto = s;
            saveSet("auto", s);
        } else {
            if (find(sFlagged, v.channelId, name) != null) return;
            Set<String> s = new HashSet<String>(sFlagged);
            s.add(entry(v.channelId, name, reason));
            sFlagged = s;
            saveSet("flagged", s);
        }
    }

    /** Main thread: tell the user why, and skip the video if it's still playing and should be hidden. */
    static void onMain(final Video v, final String reason, final boolean skip) {
        sMain.post(new Runnable() {
            @Override
            public void run() {
                try {
                    Context c = ctx();
                    if (c == null) return;
                    String who = v.getAuthor() == null ? "this channel" : v.getAuthor();
                    String msg = skip ? "RealTube skipped " + who + ": " + reason + ". Menu \u2192 \"Not AI\" if that's wrong."
                            : "RealTube: " + who + " may be AI (" + reason + "). Tagged \"AI?\".";
                    Toast.makeText(c, msg, Toast.LENGTH_LONG).show();
                    if (!skip) return;
                    PlaybackPresenter pp = PlaybackPresenter.instance(c);
                    Video now = pp.getVideo();
                    if (now == null || v.videoId == null || !v.videoId.equals(now.videoId)) return;
                    Object ctl = pp.getController(VideoLoaderController.class);
                    if (ctl instanceof VideoLoaderController) ((VideoLoaderController) ctl).loadNext();
                } catch (Throwable ignored) {
                }
            }
        });
    }

    // ===================== background pre-check of feed videos =====================

    static void queuePrecheck(Video v) {
        if (v.videoId == null || v.channelId == null || v.isLive || v.isUpcoming) return;
        synchronized (sQueued) {
            if (sQueued.contains(v.channelId) || sQueued.size() > 2000) return;
            sQueued.add(v.channelId);
        }
        if (!sQueue.offerLast(v)) return;
        startWorker();
    }

    static synchronized void startWorker() {
        if (sWorkerStarted) return;
        sWorkerStarted = true;
        Thread t = new Thread(new Runnable() {
            @Override
            public void run() {
                long windowStart = System.currentTimeMillis();
                int inWindow = 0;
                while (true) {
                    try {
                        Video v = sQueue.takeFirst();
                        long now = System.currentTimeMillis();
                        if (now - windowStart > 60L * 60 * 1000) {
                            windowStart = now;
                            inWindow = 0;
                        }
                        if (inWindow >= 20) {        // at most 20 background checks an hour
                            Thread.sleep(60L * 60 * 1000 - (now - windowStart));
                            continue;
                        }
                        inWindow++;
                        if (!sPrecheck || isAllowed(v.channelId, v.getAuthor()) || find(sAuto, v.channelId, v.getAuthor()) != null) continue;
                        String page = AiNet.get(AiNet.watchUrl(v.videoId));
                        String reason = AiNet.youtubeLabel(page);
                        if (reason == null && AiNet.descriptionSaysAi(page)) reason = "the description says it was made with AI";
                        if (reason != null) remember("auto", v, reason + " (found in the background)");
                        Thread.sleep(30000);
                    } catch (InterruptedException e) {
                        return;
                    } catch (Throwable ignored) {
                    }
                }
            }
        });
        t.setDaemon(true);
        t.setPriority(Thread.MIN_PRIORITY);
        t.start();
    }

    // ===================== video menu =====================

    public static void appendMarkButton(final AppDialogPresenter dialog, final Video v, final VideoMenuPresenter.VideoMenuCallback cb) {
        try {
            if (dialog == null || v == null || v.isChapter) return;
            load();
            final String id = v.channelId;
            final String name = v.getAuthor();
            final boolean tagged = v.title != null && v.title.startsWith(TAG);

            if (tagged) {
                dialog.appendSingleButton(UiOptionItem.from("Why is this tagged \"AI?\"", new OptionCallback() {
                    @Override
                    public void onSelect(OptionItem item) {
                        toast("Tagged because: " + whyTagged(id, name) + ". Use \"Not AI\" if that's wrong.");
                        dialog.closeDialog();
                    }
                }));
            }

            if (v.videoId != null) {
                dialog.appendSingleButton(UiOptionItem.from("Report channel as AI (hide + send to community list)", new OptionCallback() {
                    @Override
                    public void onSelect(OptionItem item) {
                        markChannel(v, true);
                        dontRecommend(v);
                        if (id == null) {
                            toast("Channel hidden. Couldn't send the report (channel ID unknown).");
                        } else {
                            send("report", v);
                            toast("Reported as AI, thanks! Channel hidden and sent for review.");
                        }
                        if (cb != null) cb.onItemAction(v, 2);
                        dialog.closeDialog();
                    }
                }));
            }

            final boolean marked = find(sMarked, id, name) != null;
            dialog.appendSingleButton(UiOptionItem.from(marked ? "Unmark channel as AI" : "Mark channel as AI (hide everywhere)", new OptionCallback() {
                @Override
                public void onSelect(OptionItem item) {
                    markChannel(v, !marked);
                    if (!marked) dontRecommend(v);
                    toast(marked ? "Channel unmarked" : "Channel marked as AI and hidden");
                    if (!marked && cb != null) cb.onItemAction(v, 2);
                    dialog.closeDialog();
                }
            }));

            if (v.videoId != null) {
                final boolean videoMarked = sMarkedVideos.contains(v.videoId);
                dialog.appendSingleButton(UiOptionItem.from(videoMarked ? "Unmark this video as AI" : "Mark only this video as AI", new OptionCallback() {
                    @Override
                    public void onSelect(OptionItem item) {
                        Set<String> s = new HashSet<String>(sMarkedVideos);
                        if (videoMarked) s.remove(v.videoId);
                        else s.add(v.videoId);
                        sMarkedVideos = s;
                        saveSet("marked_videos", s);
                        toast(videoMarked ? "Video unmarked" : "This video is hidden; the rest of the channel stays");
                        if (!videoMarked && cb != null) cb.onItemAction(v, 2);
                        dialog.closeDialog();
                    }
                }));
            }

            final boolean allowed = find(sNotAi, id, name) != null;
            dialog.appendSingleButton(UiOptionItem.from(allowed ? "Remove from your \"Not AI\" list" : "Not AI \u2013 always show this channel", new OptionCallback() {
                @Override
                public void onSelect(OptionItem item) {
                    if (allowed) {
                        sNotAi = without(sNotAi, id, name);
                        saveSet("not_ai", sNotAi);
                        toast("Removed from your \"Not AI\" list");
                    } else {
                        allowChannel(id, name);
                        untag(v);
                        if (id != null && isOnAnyList(id, name)) send("notai", v);
                        toast("Got it \u2013 " + (name == null ? "this channel" : name) + " will always show." + (id != null && isOnAnyList(id, name) ? " Sent to reviewers too." : ""));
                    }
                    dialog.closeDialog();
                }
            }));
        } catch (Throwable ignored) {
        }
    }

    static boolean isOnAnyList(String id, String name) {
        return sConfirmed.matches(id, name) || sProbableSet.matches(id, name) || find(sAuto, id, name) != null || find(sFlagged, id, name) != null;
    }

    static String whyTagged(String id, String name) {
        String f = find(sFlagged, id, name);
        if (f != null && reasonOf(f) != null) return reasonOf(f);
        if (sProbableSet.matches(id, name)) return "it's on a \"probably AI\" list (AiSList warn list or several RealTube reports)";
        return "it looks like AI";
    }

    static void markChannel(Video v, boolean mark) {
        load();
        String id = v.channelId, name = v.getAuthor();
        Set<String> s = without(sMarked, id, name);
        if (mark) s.add(entry(id, name, null));
        sMarked = s;
        saveSet("marked", s);
        if (mark) {
            sNotAi = without(sNotAi, id, name);
            saveSet("not_ai", sNotAi);
        }
    }

    /** Not AI: always show this channel and forget local detections. */
    static void allowChannel(String id, String name) {
        Set<String> s = without(sNotAi, id, name);
        s.add(entry(id, name, null));
        sNotAi = s;
        saveSet("not_ai", s);
        sMarked = without(sMarked, id, name);
        saveSet("marked", sMarked);
        sAuto = without(sAuto, id, name);
        saveSet("auto", sAuto);
        sFlagged = without(sFlagged, id, name);
        saveSet("flagged", sFlagged);
        synchronized (sRecent) {
            if (id != null) sRecent.remove(id);
            if (name != null) sRecent.remove(name);
        }
        saveRecent();
    }

    static void send(final String type, final Video v) {
        final String id = v.channelId, name = v.getAuthor(), vid = v.videoId;
        bg(new Runnable() {
            @Override
            public void run() {
                AiNet.sendToRelay(type, id, name, vid, deviceId());
            }
        });
    }

    public static String deviceId() {
        SharedPreferences p = prefs();
        if (p == null) return "unknown-device";
        String id = p.getString("device_id", null);
        if (id == null) {
            id = UUID.randomUUID().toString();
            p.edit().putString("device_id", id).apply();
        }
        return id;
    }

    static void toast(String msg) {
        try {
            MessageHelpers.showMessage(ctx(), msg);
        } catch (Throwable ignored) {
        }
    }

    // ===================== settings =====================

    static void addToggle(List<OptionItem> list, String title, String key, boolean on) {
        list.add(UiOptionItem.from(title, new AiFilter(key), on));
    }

    @SuppressWarnings({"rawtypes", "unchecked"})
    public static void addOption(List list) {
        try {
            load();
            addToggle(list, "Hide AI-generated content (keywords)", "hide_ai_content", sKeywords);
            addToggle(list, "Hide channels on community AI lists", "ai_lists", sLists);
            addToggle(list, "Also catch channels that are probably AI (AiSList warn list + channels several RealTube users reported)", "ai_warn", sProbable);
            addToggle(list, "Check YouTube's AI label and the description when a video plays (skip and block channel)", "ai_label", sLabel);
            addToggle(list, "Check viewer comments when a video plays (flags the channel if many say it's AI)", "ai_comments", sComments);
            addToggle(list, "Flag new or mass-uploading channels (channel age and upload rate)", "ai_uploads", sUploads);
            addToggle(list, "Check home feed videos in the background (slower devices may stutter)", "ai_precheck", sPrecheck);
            addToggle(list, "Hide \"probably AI\" videos instead of tagging them \"AI?\"", "ai_hide_probable", sHideProbable);
            addToggle(list, "Hide Shorts from channels you don't follow", "ai_shorts", sShorts);
            addToggle(list, "Help find new AI channels: send IDs of channels that are on no list to RealTube's AI checker (no account or viewing data)", "ai_share", sShare);
            addToggle(list, "Never filter channels I subscribe to", "ai_keep_subs", sKeepSubs);
            addToggle(list, "Tell YouTube \"Don't recommend channel\" for channels RealTube hides (cleans up your recommendations)", "ai_tell_youtube", sTellYouTube);
            int recent;
            synchronized (sRecent) {
                recent = sRecent.size();
            }
            addToggle(list, "Recently hidden by RealTube (" + recent + " channels, " + sHiddenCount + " videos so far) \u2013 see why, restore", "show_recent", false);
            addToggle(list, "Filter status \u2013 lists: " + sListInfo + "; " + sChecked + " videos checked", "show_status", false);
            int notAi = sNotAi.size();
            if (notAi > 0) addToggle(list, "Clear your \"Not AI\" list (" + notAi + ")", "clear_not_ai", false);
            int marks = sMarked.size() + sMarkedVideos.size();
            if (marks > 0) addToggle(list, "Unmark all channels and videos you marked as AI (" + marks + ")", "clear_marked", false);
            int found = sAuto.size() + sFlagged.size();
            if (found > 0) addToggle(list, "Forget channels RealTube detected on its own (" + found + ")", "clear_auto", false);
        } catch (Throwable ignored) {
        }
    }

    @Override
    public void onSelect(OptionItem item) {
        load();
        if ("show_recent".equals(mKey)) {
            showRecent();
            return;
        }
        if ("show_status".equals(mKey)) {
            showStatus();
            return;
        }
        if ("clear_not_ai".equals(mKey)) {
            sNotAi = new HashSet<String>();
            saveSet("not_ai", sNotAi);
            toast("\"Not AI\" list cleared");
            return;
        }
        if ("clear_marked".equals(mKey)) {
            sMarked = new HashSet<String>();
            sMarkedVideos = new HashSet<String>();
            saveSet("marked", sMarked);
            saveSet("marked_videos", sMarkedVideos);
            toast("Everything you marked as AI was unmarked");
            return;
        }
        if ("clear_auto".equals(mKey)) {
            sAuto = new HashSet<String>();
            sFlagged = new HashSet<String>();
            saveSet("auto", sAuto);
            saveSet("flagged", sFlagged);
            toast("RealTube's own detections were cleared");
            return;
        }
        boolean on = item.isSelected();
        if ("hide_ai_content".equals(mKey)) sKeywords = on;
        else if ("ai_lists".equals(mKey)) sLists = on;
        else if ("ai_warn".equals(mKey)) sProbable = on;
        else if ("ai_label".equals(mKey)) sLabel = on;
        else if ("ai_comments".equals(mKey)) sComments = on;
        else if ("ai_uploads".equals(mKey)) sUploads = on;
        else if ("ai_precheck".equals(mKey)) sPrecheck = on;
        else if ("ai_hide_probable".equals(mKey)) sHideProbable = on;
        else if ("ai_shorts".equals(mKey)) sShorts = on;
        else if ("ai_keep_subs".equals(mKey)) sKeepSubs = on;
        else if ("ai_tell_youtube".equals(mKey)) sTellYouTube = on;
        else if ("ai_share".equals(mKey)) sShare = on;
        saveBool(mKey, on);
        if (("ai_lists".equals(mKey) || "ai_warn".equals(mKey)) && on) reloadLists(false);
    }

    /** Diagnostics: what loaded, what was checked, recent events. Picking "Reload" forces a fresh download. */
    static void showStatus() {
        try {
            Context c = ctx();
            if (c == null) return;
            final AppDialogPresenter d = AppDialogPresenter.instance(c);
            List<OptionItem> items = new ArrayList<OptionItem>();
            OptionCallback none = new OptionCallback() {
                @Override
                public void onSelect(OptionItem item) {
                }
            };
            long age = sListsAt == 0 ? -1 : (System.currentTimeMillis() - sListsAt) / 60000;
            items.add(UiOptionItem.from("Lists: " + sListInfo + (age >= 0 ? " (loaded " + age + " min ago)" : ""), none));
            items.add(UiOptionItem.from("Videos checked: " + sChecked + ", without a channel ID: " + sNoId + ", hidden: " + sHiddenNow + " (" + sByName + " matched by name; " + sLearned.size() + " names learned)", none));
            items.add(UiOptionItem.from("Filters on: " + (isEnabled() ? "yes" : "NO"), none));
            items.add(UiOptionItem.from("\u21bb Reload the lists now", new OptionCallback() {
                @Override
                public void onSelect(OptionItem item) {
                    reloadLists(true);
                    toast("Reloading lists\u2026 open Filter status again in a few seconds");
                    d.closeDialog();
                }
            }));
            List<String> t;
            synchronized (sTrace) {
                t = new ArrayList<String>(sTrace);
            }
            for (String line : t) items.add(UiOptionItem.from(line, none));
            d.appendStringsCategory("Filter status", items);
            d.showDialog("RealTube filter status");
        } catch (Throwable ignored) {
        }
    }

    /** Dialog listing recently hidden channels with the reason; picking one restores it (Not AI). */
    static void showRecent() {
        try {
            Context c = ctx();
            if (c == null) return;
            final AppDialogPresenter d = AppDialogPresenter.instance(c);
            List<OptionItem> items = new ArrayList<OptionItem>();
            List<Map.Entry<String, String>> entries;
            synchronized (sRecent) {
                entries = new ArrayList<Map.Entry<String, String>>(sRecent.entrySet());
            }
            for (int i = entries.size() - 1; i >= 0; i--) {
                final String key = entries.get(i).getKey();
                String[] f = entries.get(i).getValue().split("\t", 2);
                final String name = f[0];
                String reason = f.length > 1 ? f[1] : "";
                items.add(UiOptionItem.from(name + " \u2014 " + reason, new OptionCallback() {
                    @Override
                    public void onSelect(OptionItem item) {
                        String id = key.startsWith("UC") && key.length() == 24 ? key : null;
                        allowChannel(id, name);
                        toast(name + " will show again (added to your \"Not AI\" list)");
                        d.closeDialog();
                    }
                }));
            }
            if (items.isEmpty()) {
                toast("Nothing hidden yet");
                return;
            }
            d.appendStringsCategory("Pick a channel to always show it", items);
            d.showDialog("Recently hidden by RealTube");
        } catch (Throwable ignored) {
        }
    }

    // ===================== first-run welcome =====================

    /** Once per install (and once after updating to this version): explain the filters and offer the main choices. */
    static void maybeWelcome() {
        if (sWelcomeQueued) return;
        sWelcomeQueued = true;
        SharedPreferences p = prefs();
        if (p == null || p.getBoolean("welcome_shown", false)) return;
        sMain.postDelayed(new Runnable() {
            @Override
            public void run() {
                showWelcome();
            }
        }, 4000);
    }

    static void setAll(boolean on) {
        sKeywords = sLists = sProbable = sLabel = sComments = sUploads = on;
        if (!on) sPrecheck = false;
        SharedPreferences p = prefs();
        if (p != null) {
            SharedPreferences.Editor e = p.edit();
            for (String k : new String[]{"hide_ai_content", "ai_lists", "ai_warn", "ai_label", "ai_comments", "ai_uploads"})
                e.putBoolean(k, on);
            if (!on) e.putBoolean("ai_precheck", false);
            e.apply();
        }
        changed();
        if (on) reloadLists(false);
    }

    static void showWelcome() {
        try {
            Context c = ctx();
            SharedPreferences p = prefs();
            if (c == null || p == null) return;
            p.edit().putBoolean("welcome_shown", true).apply();
            final AppDialogPresenter d = AppDialogPresenter.instance(c);
            List<OptionItem> items = new ArrayList<OptionItem>();
            items.add(UiOptionItem.from("\u2714 Use the recommended AI filters (on now)", new OptionCallback() {
                @Override
                public void onSelect(OptionItem item) {
                    setAll(true);
                    toast("AI filters are on. Change them anytime: Settings \u2192 General \u2192 Hide content");
                    d.closeDialog();
                }
            }));
            items.add(UiOptionItem.from("Also hide Shorts from channels I don't follow", new OptionCallback() {
                @Override
                public void onSelect(OptionItem item) {
                    sShorts = true;
                    saveBool("ai_shorts", true);
                    toast("Shorts from channels you don't follow will be hidden");
                }
            }));
            items.add(UiOptionItem.from("Hide \"probably AI\" videos instead of tagging them \"AI?\"", new OptionCallback() {
                @Override
                public void onSelect(OptionItem item) {
                    sHideProbable = true;
                    saveBool("ai_hide_probable", true);
                    toast("Probably-AI videos will be hidden instead of tagged");
                }
            }));
            items.add(UiOptionItem.from("Help find new AI channels (shares channel IDs only, no account data)", new OptionCallback() {
                @Override
                public void onSelect(OptionItem item) {
                    sShare = true;
                    saveBool("ai_share", true);
                    toast("Thanks! Unknown channels will be checked by RealTube's AI checker");
                }
            }));
            items.add(UiOptionItem.from("Turn the AI filters off", new OptionCallback() {
                @Override
                public void onSelect(OptionItem item) {
                    setAll(false);
                    toast("AI filters are off. Turn them on anytime: Settings \u2192 General \u2192 Hide content");
                    d.closeDialog();
                }
            }));
            items.add(UiOptionItem.from("See an AI video? Video menu \u2192 \"Report channel as AI\". Hidden by mistake? \u2192 \"Not AI\"", new OptionCallback() {
                @Override
                public void onSelect(OptionItem item) {
                    d.closeDialog();
                }
            }));
            d.appendStringsCategory("RealTube hides AI-generated videos", items);
            d.showDialog("Welcome to RealTube");
        } catch (Throwable ignored) {
        }
    }

    // ===================== train YouTube =====================

    /**
     * Sends YouTube's own "Don't recommend channel" feedback for a hidden AI channel, so the recommendations
     * themselves get cleaner over time. Once per channel, at most 30 an hour, only when YouTube gave us a token
     * (signed in, home/recommendation rows).
     */
    static void dontRecommend(Video v) {
        try {
            if (!sTellYouTube || v == null) return;
            MediaItem mi = v.mediaItem;
            if (mi == null) return;
            final String token = mi.getFeedbackToken2();
            if (token == null || token.length() == 0) return;
            String key = v.channelId != null ? v.channelId : v.getAuthor();
            if (key == null) return;
            synchronized (TOLD_LOCK) {
                if (sTold.contains(key)) return;
                long now = System.currentTimeMillis();
                if (now - sToldWindow > 60L * 60 * 1000) {
                    sToldWindow = now;
                    sToldInWindow = 0;
                }
                if (sToldInWindow >= 30) return;
                sToldInWindow++;
                Set<String> s = new HashSet<String>(sTold);
                if (s.size() > 20000) s.clear();
                s.add(key);
                sTold = s;
                saveSet("told_youtube", s);
            }
            bg(new Runnable() {
                @Override
                public void run() {
                    try {
                        YouTubeServiceManager.instance().getMediaItemService().markAsNotInterested(token);
                        Thread.sleep(2000);
                    } catch (Throwable ignored) {
                    }
                }
            });
        } catch (Throwable ignored) {
        }
    }

    // ===================== shared AI checker (opt-in) =====================

    /** Sends a channel that's on no list to RealTube's AI checker (one every 8 s, at most 150 a day). */
    static void queueChecker(Video v) {
        synchronized (TOLD_LOCK) {
            if (sAsked.contains(v.channelId)) return;
            Set<String> s = new HashSet<String>(sAsked);
            if (s.size() > 5000) s.clear();
            s.add(v.channelId);
            sAsked = s;
        }
        if (!sScoreQueue.offerLast(v)) return;
        startScoreWorker();
    }

    static synchronized void startScoreWorker() {
        if (sScoreWorker) return;
        sScoreWorker = true;
        Thread t = new Thread(new Runnable() {
            @Override
            public void run() {
                String day = "";
                int today = 0;
                while (true) {
                    try {
                        Video v = sScoreQueue.takeFirst();
                        String d = new java.text.SimpleDateFormat("yyyyMMdd", java.util.Locale.US).format(new java.util.Date());
                        if (!d.equals(day)) {
                            day = d;
                            today = 0;
                        }
                        if (!sShare || today >= 150) continue;
                        today++;
                        saveSet("asked_checker", sAsked);
                        String[] r = AiNet.askChecker(v.channelId, deviceId());
                        if (r != null && Integer.parseInt(r[0]) >= 80 && !isAllowed(v.channelId, v.getAuthor()))
                            remember("flagged", v, "RealTube's AI checker: " + (r[1].length() > 0 ? r[1] : "looks like an AI channel"));
                        Thread.sleep(8000);
                    } catch (InterruptedException e) {
                        return;
                    } catch (Throwable ignored) {
                    }
                }
            }
        }, "RealTube-checker");
        t.setDaemon(true);
        t.setPriority(Thread.MIN_PRIORITY);
        t.start();
    }
}
