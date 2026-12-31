package com.liskovsoft.smartyoutubetv2.common.utils;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLDecoder;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * RealTube: network and page-parsing helpers for the AI filter.
 * Plain Java (no Android classes) so it can be tested on a desktop JVM.
 */
public final class AiNet {
    private AiNet() {}

    static final String UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36";
    public static final String RELAY = "https://ai-channel-list-relay.mytguy.workers.dev/report";
    static final String RAW = "https://raw.githubusercontent.com/";
    public static final String[] CONFIRMED_LISTS = {
            RAW + "Override92/AiSList/main/AiSList/aislist_blocklist_channelids.txt",
            RAW + "Override92/AiSList/main/AiSList/aislist_blocklist.txt",   // handles: match tiles that carry no channel ID by name
            RAW + "mytmoto/youtube-ai-channel-list/main/list.txt",
            RAW + "NikoboiNFTB/DeSlop/refs/heads/main/block/list.txt"};
    public static final String[] PROBABLE_LISTS = {
            RAW + "Override92/AiSList/main/AiSList/aislist_warnlist_channelids.txt",
            RAW + "Override92/AiSList/main/AiSList/aislist_warnlist.txt",
            RAW + "mytmoto/youtube-ai-channel-list/main/probable.txt",
            "https://ai-channel-list-relay.mytguy.workers.dev/probable.txt"};
    public static final String SCORE = "https://ai-channel-list-relay.mytguy.workers.dev/score";
    public static final String[] ALLOW_LISTS = {
            RAW + "mytmoto/youtube-ai-channel-list/main/allow.txt"};

    // ---------- HTTP ----------

    public static String get(String url) throws Exception {
        HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection();
        try {
            c.setConnectTimeout(15000);
            c.setReadTimeout(20000);
            c.setRequestProperty("User-Agent", UA);
            c.setRequestProperty("Accept-Language", "en-US,en;q=0.9");
            c.setRequestProperty("Cookie", "SOCS=CAI; CONSENT=YES+1");
            return read(c.getInputStream());
        } finally {
            c.disconnect();
        }
    }

    public static String post(String url, String json, String userAgent) throws Exception {
        HttpURLConnection c = (HttpURLConnection) new URL(url).openConnection();
        try {
            c.setConnectTimeout(15000);
            c.setReadTimeout(20000);
            c.setRequestMethod("POST");
            c.setDoOutput(true);
            c.setRequestProperty("Content-Type", "application/json");
            c.setRequestProperty("User-Agent", userAgent);
            c.setRequestProperty("Accept-Language", "en-US,en;q=0.9");
            c.setRequestProperty("Cookie", "SOCS=CAI; CONSENT=YES+1");
            OutputStream o = c.getOutputStream();
            o.write(json.getBytes("UTF-8"));
            o.close();
            int code = c.getResponseCode();
            InputStream in = code >= 400 ? c.getErrorStream() : c.getInputStream();
            return in == null ? "" : read(in);
        } finally {
            c.disconnect();
        }
    }

    static String read(InputStream in) throws Exception {
        ByteArrayOutputStream b = new ByteArrayOutputStream();
        byte[] buf = new byte[16384];
        int n;
        while ((n = in.read(buf)) >= 0) {
            b.write(buf, 0, n);
            if (b.size() > 6000000) break;
        }
        in.close();
        return new String(b.toByteArray(), "UTF-8");
    }

    public static String json(String s) {
        if (s == null) return "null";
        StringBuilder b = new StringBuilder("\"");
        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);
            if (ch == '"' || ch == '\\') b.append('\\').append(ch);
            else if (ch < 0x20) b.append(String.format("\\u%04x", (int) ch));
            else b.append(ch);
        }
        return b.append('"').toString();
    }

    /** Sends a report ("report" or "notai") to the RealTube relay. Returns true on HTTP success. */
    public static boolean sendToRelay(String type, String channelId, String name, String videoId, String device) {
        try {
            String body = "{\"type\":" + json(type) + ",\"channelId\":" + json(channelId) + ",\"name\":" + json(name)
                    + ",\"videoId\":" + json(videoId) + ",\"device\":" + json(device) + "}";
            String r = post(RELAY, body, "RealTube");
            return r.contains("\"ok\":true");
        } catch (Throwable t) {
            return false;
        }
    }

    // ---------- channel lists ----------

    /** One parsed list: channel IDs, lowercase @handles, and loose name keys. */
    public static final class ChannelSet {
        public final Set<String> ids = new HashSet<String>();
        public final Set<String> handles = new HashSet<String>();
        public final Set<String> names = new HashSet<String>();

        public boolean isEmpty() { return ids.isEmpty() && handles.isEmpty() && names.isEmpty(); }

        public boolean matches(String channelId, String author) {
            if (channelId != null && ids.contains(channelId)) return true;
            String k = loose(author);
            return k != null && names.contains(k);
        }

        public boolean hasHandle(String handle) {
            return handle != null && handles.contains(handle.toLowerCase());
        }
    }

    static final Pattern ID = Pattern.compile("UC[A-Za-z0-9_-]{22}");
    static final Pattern HANDLE = Pattern.compile("@([^/?#\\s\"]+)");

    /** Lowercase letters and digits only; null when too short to match safely. */
    public static String loose(String s) {
        if (s == null) return null;
        StringBuilder b = new StringBuilder(s.length());
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (Character.isLetterOrDigit(c)) b.append(Character.toLowerCase(c));
        }
        return b.length() < 6 ? null : b.toString();
    }

    public static void parseInto(String text, ChannelSet into) {
        if (text == null) return;
        for (String line : text.split("\n")) {
            line = line.trim();
            if (line.length() == 0 || line.charAt(0) == '#' || line.charAt(0) == '!') continue;
            if (line.length() == 24 && line.startsWith("UC")) {   // plain channel-ID line (most of the big lists)
                into.ids.add(line);
                continue;
            }
            Matcher m = ID.matcher(line);
            if (m.find()) {
                into.ids.add(m.group());
                int hash = line.indexOf(" # ");
                if (hash > 0) {   // "<id> @handle # Channel Name" -> also match by name (tiles without a channel ID)
                    String k = loose(line.substring(hash + 3));
                    if (k != null && k.length() >= 6) into.names.add(k);
                }
            }
            m = HANDLE.matcher(line);
            if (m.find()) {
                String h = m.group(1).toLowerCase();
                into.handles.add(h);
                String k = loose(h);
                if (k != null) into.names.add(k);
                k = loose(h.replaceFirst("-[a-z0-9]{1,5}$", ""));
                if (k != null) into.names.add(k);
            }
        }
    }

    /** Downloads every URL and joins the bodies; failures are skipped. Returns null if nothing came back. */
    public static volatile String sLastDownloadError = "none";

    public static String download(String[] urls) {
        StringBuilder b = new StringBuilder();
        int ok = 0;
        for (String u : urls) {
            try {
                b.append(get(u)).append('\n');
                ok++;
            } catch (Throwable t) {
                String m = t.getMessage();
                sLastDownloadError = t.getClass().getSimpleName() + (m == null ? "" : ": " + m);
            }
        }
        return ok == 0 ? null : b.toString();
    }

    // ---------- keyword patterns ----------

    public static final Pattern TEXT = Pattern.compile("(?iu)(\\bai[\\s\\-]*(generated|made|created|art|artwork|animation|animated|music|songs?|covers?|voices?|voiced|narrat\\w*|films?|movies?|videos?|shorts?|stor(y|ies)|slop|influencers?|avatars?|bab(y|ies)|cats?|dogs?|animals?|edits?|remix(es)?|version|vocals?|singers?|rappers?|bands?|trailers?|images?|clips?|sings|singing|anime|horror|comics?|presenter|host|actors?|girls?|models?|tts|gen|generator|slideshow|reimagined)\\b|\\b(generated|made|created|produced|animated|written|voiced|narrated|composed)\\s+(entirely\\s+)?(by|with|using|via)\\s+(an?\\s+)?(ai|a\\.i\\.|artificial intelligence|chatgpt|gpt|sora|veo|midjourney|runway|kling|suno|udio|elevenlabs|stable diffusion|dall[\\s\\-]?e)\\b|\\bartificial intelligence (generated|created|made)\\b|[\\(\\[\\{]\\s*a\\.?i\\.?\\s*[\\)\\]\\}]|\\b(openai\\s+sora|sora\\s*ai|sora\\s*2|google\\s+veo|veo\\s*[23]|midjourney|runway\\s*(gen|ml)|kling\\s*ai|pika\\s*labs|hailuo|minimax\\s+video|luma\\s+(dream|ai)|suno\\s*ai|udio\\s*ai|stable\\s+diffusion|dall[\\s\\-]?e\\s*[23]?|elevenlabs|deepfakes?|text[\\s\\-]to[\\s\\-]video|image[\\s\\-]to[\\s\\-]video)\\b|#(ai|aiart|aigenerated|aivideo|aimusic|aianimation|aicover|aishorts|aistory|sora|soraai|veo|veo3|midjourney|suno|kling|klingai|runway|deepfake|stablediffusion)\\b)");
    public static final Pattern AUTHOR = Pattern.compile("(?iu)(\\ba\\.i\\.?|\\bai\\b|\\bai[a-z]*tv\\b|\\bsora\\s*ai\\b|\\bsuno\\b|\\bmidjourney\\b|\\bdeepfakes?\\b)");
    public static final Pattern DESC = Pattern.compile("(?iu)(\\b(is|are|was|were|fully|entirely|completely|100%)\\s+ai[\\s\\-]?generated\\b|\\b(generated|made|created|produced|animated|voiced|narrated|composed|edited|written)\\s+(entirely\\s+|fully\\s+|completely\\s+)?(by|with|using|via)\\s+(an?\\s+)?(ai|a\\.i\\.|artificial intelligence|sora|veo|midjourney|runway|kling|suno|udio|elevenlabs|hailuo|pika|luma|stable diffusion|dall[\\s\\-]?e)\\b|#(aigenerated|aiart|aivideo|aimusic|aianimation|aishorts|aistory|aicover|aiartwork|soraai|veo3|klingai|sunoai|midjourney|aislop)\\b|\\b(ai|artificial intelligence)\\s+(voice|narration|voiceover|voice-over|visuals|images|footage)\\s+(used|by|from)\\b|\\bcontains\\s+ai[\\s\\-]?generated\\b)");
    /** A comment saying the video is AI-made. */
    public static final Pattern COMPLAINT = Pattern.compile("(?iu)(\\bai[\\s\\-]?(generated|slop|made|voice|voiced|narrat\\w*|art|garbage|crap|trash|junk|content|channel|images?|animation|fake|bs)\\b|\\b(this|that|it|video|channel|voice|narrat\\w*|music|song|art|pictures?|images?|thumbnail|animation|story|script|everything|all of this|this whole thing)\\s*(is|are|'s|looks|sounds|feels|seems)\\s+(like\\s+|so\\s+|totally\\s+|obviously\\s+|clearly\\s+|completely\\s+|100%\\s+|just\\s+)?(ai|a\\.i\\.)\\b|\\b(made|created|generated|done)\\s+(with|by|using)\\s+ai\\b|\\b(fake|obviously|clearly|blatant(ly)?|cheap|lazy|terrible|bad|another)\\s+ai\\b|\\bai\\s+(again|everywhere|nonsense|rubbish)\\b|\\bstop\\s+(posting|making|uploading)\\s+ai\\b|\\breport(ed)?\\s+(this|for)\\s+(ai|being ai)\\b|\\bdislike[d]?\\s+(for|because)\\s+ai\\b)");

    // ---------- watch page ----------

    public static String watchUrl(String videoId) {
        return "https://www.youtube.com/watch?hl=en&gl=US&v=" + videoId;
    }

    /** YouTube's own AI / altered-content disclosure, or null. */
    public static String youtubeLabel(String page) {
        if (page == null) return null;
        if (page.contains("Altered or synthetic content")) return "YouTube's AI label";
        int i = page.indexOf("howThisWasMade");
        if (i >= 0) {
            String w = page.substring(i, Math.min(page.length(), i + 8000));
            if (w.contains("Made with AI") || w.contains("digitally generated") || w.contains("AI-generated") || w.contains("synthetic"))
                return "YouTube's AI label";
        }
        return null;
    }

    public static String description(String page) {
        if (page == null) return null;
        int i = page.indexOf("\"shortDescription\":\"");
        if (i < 0) return null;
        i += 20;
        int end = Math.min(page.length(), i + 6000);
        String d = page.substring(i, end);
        int q = d.indexOf("\",\"");
        if (q > 0) d = d.substring(0, q);
        return d.replace("\\n", " ");
    }

    public static boolean descriptionSaysAi(String page) {
        String d = description(page);
        return d != null && DESC.matcher(d).find();
    }

    /** The video owner's @handle (lowercase), or null. */
    public static String ownerHandle(String page) {
        if (page == null) return null;
        int o = page.indexOf("videoOwnerRenderer");
        if (o < 0) return null;
        int h = page.indexOf("\"canonicalBaseUrl\":\"/@", o);
        if (h < 0 || h - o > 6000) return null;
        h += 22;
        int e = page.indexOf('"', h);
        if (e <= h) return null;
        try {
            return URLDecoder.decode(page.substring(h, e), "UTF-8").toLowerCase();
        } catch (Exception ex) {
            return null;
        }
    }

    static final Pattern OWNER_ID = Pattern.compile("\"channelId\":\"(UC[A-Za-z0-9_-]{22})\"");

    public static String ownerChannelId(String page) {
        if (page == null) return null;
        Matcher m = OWNER_ID.matcher(page);
        return m.find() ? m.group(1) : null;
    }

    /** True when the page marks the channel owner as verified (big brands, news, established creators). */
    public static boolean ownerVerified(String page) {
        if (page == null) return false;
        int o = page.indexOf("videoOwnerRenderer");
        if (o < 0) o = page.indexOf("\"header\"");
        if (o < 0) return false;
        String w = page.substring(o, Math.min(page.length(), o + 6000));
        return w.contains("BADGE_STYLE_TYPE_VERIFIED") || w.contains("CHECK_CIRCLE_THICK") || w.contains("\"Verified\"");
    }

    // ---------- comments ----------

    static String between(String s, String start, String end, int from) {
        int a = s.indexOf(start, from);
        if (a < 0) return null;
        a += start.length();
        int b = s.indexOf(end, a);
        return b < 0 ? null : s.substring(a, b);
    }

    /** Continuation token for the comment section on a watch page, or null. */
    public static String commentsToken(String page) {
        if (page == null) return null;
        int sec = page.indexOf("\"comment-item-section\"");
        if (sec < 0) return null;
        int t = page.lastIndexOf("\"continuationCommand\":{\"token\":\"", sec);
        if (t < 0 || sec - t > 3000) return null;
        return between(page, "\"token\":\"", "\"", t);
    }

    static final Pattern COMMENT_NEW = Pattern.compile("\"content\":\\{\"content\":\"((?:[^\"\\\\]|\\\\.)*)\"");
    static final Pattern COMMENT_OLD = Pattern.compile("\"contentText\":\\{\"runs\":\\[((?:\\{\"text\":\"(?:[^\"\\\\]|\\\\.)*\"[^\\]]*?\\},?)+)\\]");
    static final Pattern RUN_TEXT = Pattern.compile("\"text\":\"((?:[^\"\\\\]|\\\\.)*)\"");

    /** Downloads the first page of top comments (usually about 20). Empty list on failure. */
    public static List<String> fetchComments(String page) {
        List<String> out = new ArrayList<String>();
        try {
            String token = commentsToken(page);
            if (token == null) return out;
            String ver = between(page, "\"INNERTUBE_CLIENT_VERSION\":\"", "\"", 0);
            if (ver == null) ver = "2.20241201.00.00";
            String body = "{\"context\":{\"client\":{\"clientName\":\"WEB\",\"clientVersion\":" + json(ver)
                    + ",\"hl\":\"en\",\"gl\":\"US\"}},\"continuation\":" + json(token) + "}";
            String r = post("https://www.youtube.com/youtubei/v1/next?prettyPrint=false", body, UA);
            Matcher m = COMMENT_NEW.matcher(r);
            while (m.find() && out.size() < 60) out.add(unescape(m.group(1)));
            if (out.isEmpty()) {
                m = COMMENT_OLD.matcher(r);
                while (m.find() && out.size() < 60) {
                    StringBuilder b = new StringBuilder();
                    Matcher t = RUN_TEXT.matcher(m.group(1));
                    while (t.find()) b.append(unescape(t.group(1)));
                    out.add(b.toString());
                }
            }
        } catch (Throwable ignored) {
        }
        return out;
    }

    static String unescape(String s) {
        return s.replace("\\n", " ").replace("\\\"", "\"").replace("\\u0026", "&").replace("\\/", "/").replace("\\\\", "\\");
    }

    /** How many comments say the video is AI. */
    public static int countComplaints(List<String> comments) {
        int n = 0;
        for (String c : comments) if (COMPLAINT.matcher(c).find()) n++;
        return n;
    }

    /** Verdict from comments: enough viewers say it's AI. */
    public static boolean commentsSayAi(int complaints, int total) {
        if (complaints < 3 || total == 0) return false;
        return total < 10 ? complaints * 4 >= total : complaints * 10 >= total;
    }

    // ---------- upload pattern ----------

    static final Pattern RECENT = Pattern.compile("\"(?:simpleText|content|text)\":\"(?:Streamed |Premiered )?(\\d+) (second|minute|hour)s? ago\"");
    static final Pattern DAY = Pattern.compile("\"(?:simpleText|content|text)\":\"(?:Streamed |Premiered )?1 day ago\"");
    static final Pattern VIDEO_ID = Pattern.compile("\"videoId\":\"([A-Za-z0-9_-]{11})\"");

    /** Rough number of uploads in the last ~day on a channel's Videos tab. -1 when unknown. */
    public static int uploadsLastDay(String channelPage) {
        if (channelPage == null) return -1;
        int grid = channelPage.indexOf("\"richGridRenderer\"");
        if (grid < 0) grid = channelPage.indexOf("\"gridRenderer\"");
        if (grid < 0) return -1;
        String g = channelPage.substring(grid);
        // split the grid into one chunk per video (a video's ID can repeat inside its own item)
        List<int[]> starts = new ArrayList<int[]>();
        List<String> ids = new ArrayList<String>();
        Matcher v = VIDEO_ID.matcher(g);
        String last = null;
        while (v.find()) {
            String id = v.group(1);
            if (id.equals(last)) continue;
            last = id;
            starts.add(new int[]{v.start()});
            ids.add(id);
        }
        Set<String> recent = new HashSet<String>();
        for (int i = 0; i < starts.size(); i++) {
            int a = starts.get(i)[0];
            int b = i + 1 < starts.size() ? starts.get(i + 1)[0] : g.length();
            String chunk = g.substring(a, b);
            if (RECENT.matcher(chunk).find() || DAY.matcher(chunk).find()) recent.add(ids.get(i));
        }
        return recent.size();
    }

    public static String channelVideosUrl(String channelId) {
        return "https://www.youtube.com/channel/" + channelId + "/videos?hl=en&gl=US";
    }

    // ---------- channel RSS feed (small: creation date + last 15 uploads) ----------

    /** What a channel's RSS feed tells us. ageDays / perDay are -1 when unknown. */
    public static final class Feed {
        public String name;
        public int ageDays = -1;
        public double perDay = -1;
        public int entries;
    }

    static long isoTime(String s) {
        try {
            java.text.SimpleDateFormat f = new java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", java.util.Locale.US);
            f.setTimeZone(java.util.TimeZone.getTimeZone("UTC"));
            return f.parse(s.substring(0, 19)).getTime();
        } catch (Throwable t) {
            return -1;
        }
    }

    public static Feed parseFeed(String x, long now) {
        if (x == null || !x.contains("<feed")) return null;
        Feed f = new Feed();
        int firstEntry = x.indexOf("<entry>");
        String head = firstEntry > 0 ? x.substring(0, firstEntry) : x;
        String t = between(head, "<title>", "</title>", 0);
        if (t != null) f.name = t.trim();
        String created = between(head, "<published>", "</published>", 0);
        if (created != null) {
            long c = isoTime(created);
            if (c > 0) f.ageDays = (int) ((now - c) / 86400000L);
        }
        List<Long> times = new ArrayList<Long>();
        int i = firstEntry;
        while (i >= 0) {
            String p = between(x, "<published>", "</published>", i);
            if (p == null) break;
            long tt = isoTime(p);
            if (tt > 0) times.add(tt);
            i = x.indexOf("<entry>", i + 7);
        }
        f.entries = times.size();
        if (times.size() >= 5) {
            long newest = Long.MIN_VALUE, oldest = Long.MAX_VALUE;
            for (long tt : times) {
                newest = Math.max(newest, tt);
                oldest = Math.min(oldest, tt);
            }
            double spanDays = Math.max((newest - oldest) / 86400000.0, 0.25);
            f.perDay = (times.size() - 1) / spanDays;
        }
        return f;
    }

    public static Feed channelFeed(String channelId) {
        try {
            return parseFeed(get("https://www.youtube.com/feeds/videos.xml?channel_id=" + channelId), System.currentTimeMillis());
        } catch (Throwable t) {
            return null;
        }
    }

    /** New or mass-uploading channel: the reason, or null. */
    public static String massUpload(Feed f) {
        if (f == null || f.perDay < 0) return null;
        String rate = f.perDay >= 10 ? String.valueOf((int) f.perDay) : String.format(java.util.Locale.US, "%.1f", f.perDay);
        if (f.perDay >= 6) return "uploads about " + rate + " videos a day";
        if (f.ageDays >= 0 && f.ageDays < 365 && f.perDay >= 3) return "new channel (" + f.ageDays + " days old) uploading " + rate + " videos a day";
        if (f.ageDays >= 0 && f.ageDays < 120 && f.perDay >= 1.5) return "brand-new channel (" + f.ageDays + " days old) uploading " + rate + " videos a day";
        return null;
    }

    /** Asks RealTube's AI checker about a channel. Returns {score, reason} or null. */
    public static String[] askChecker(String channelId, String device) {
        try {
            String r = post(SCORE, "{\"channelId\":" + json(channelId) + ",\"device\":" + json(device) + "}", "RealTube");
            Matcher m = Pattern.compile("\"score\":(\\d+)").matcher(r);
            if (!m.find()) return null;
            String reason = between(r, "\"reason\":\"", "\"", 0);
            return new String[]{m.group(1), reason == null ? "" : reason};
        } catch (Throwable t) {
            return null;
        }
    }
}
