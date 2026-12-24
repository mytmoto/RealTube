.class public Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;
.super Ljava/lang/Object;
.source "AiFilter.java"

# interfaces
.implements Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionCallback;


# static fields
.field private static sLoaded:Z
.field private static sEnabled:Z
.field private static sLists:Z
.field private static sLabel:Z
.field private static sWarn:Z
.field private static sDesc:Ljava/util/regex/Pattern;
.field private static sListStarted:Z
.field private static sText:Ljava/util/regex/Pattern;
.field private static sAuthor:Ljava/util/regex/Pattern;
.field private static volatile sHandles:Ljava/util/HashSet;
.field private static volatile sNames:Ljava/util/HashSet;
.field private static volatile sIds:Ljava/util/HashSet;
.field private static sLastChecked:Ljava/lang/String;
.field private static volatile sMarkedRaw:Ljava/util/HashSet;
.field private static volatile sMarkedIds:Ljava/util/HashSet;
.field private static volatile sMarkedNames:Ljava/util/HashSet;

# instance fields
.field private final mKey:Ljava/lang/String;


# direct methods
.method public constructor <init>(Ljava/lang/String;)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->mKey:Ljava/lang/String;
    return-void
.end method

.method private static prefs()Landroid/content/SharedPreferences;
    .locals 3
    invoke-static {}, Lcom/liskovsoft/sharedutils/prefs/GlobalPreferences;->context()Landroid/content/Context;
    move-result-object v0
    if-nez v0, :cond_0
    const/4 v0, 0x0
    return-object v0
    :cond_0
    const-string v1, "ai_content_filter"
    const/4 v2, 0x0
    invoke-virtual {v0, v1, v2}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v0
    return-object v0
.end method

.method private static load()V
    .locals 3
    sget-boolean v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sLoaded:Z
    if-nez v0, :cond_0
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->prefs()Landroid/content/SharedPreferences;
    move-result-object v0
    if-eqz v0, :cond_0
    const/4 v2, 0x0
    const-string v1, "hide_ai_content"
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z
    move-result v1
    sput-boolean v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sEnabled:Z
    const-string v1, "ai_lists"
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z
    move-result v1
    sput-boolean v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sLists:Z
    const-string v1, "ai_label"
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z
    move-result v1
    sput-boolean v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sLabel:Z
    const-string v1, "ai_warn"
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z
    move-result v1
    sput-boolean v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sWarn:Z
    const-string v1, "marked"
    const/4 v2, 0x0
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getStringSet(Ljava/lang/String;Ljava/util/Set;)Ljava/util/Set;
    move-result-object v1
    invoke-static {v1}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->setMarkedRaw(Ljava/util/Set;)V
    const/4 v1, 0x1
    sput-boolean v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sLoaded:Z
    :cond_0
    return-void
.end method

# true when any list filter (keywords or community lists) is on
.method public static isEnabled()Z
    .locals 1
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->load()V
    sget-boolean v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sEnabled:Z
    if-nez v0, :cond_0
    sget-boolean v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sLists:Z
    if-nez v0, :cond_0
    sget-object v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sMarkedRaw:Ljava/util/HashSet;
    if-eqz v0, :cond_1
    invoke-virtual {v0}, Ljava/util/HashSet;->isEmpty()Z
    move-result v0
    if-nez v0, :cond_1
    const/4 v0, 0x1
    :cond_0
    return v0
    :cond_1
    const/4 v0, 0x0
    return v0
.end method

.method private static patterns()V
    .locals 2
    sget-object v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sText:Ljava/util/regex/Pattern;
    if-nez v0, :cond_0
    const-string v0, "(?iu)(\\bai[\\s\\-]*(generated|made|created|art|artwork|animation|animated|music|songs?|covers?|voices?|voiced|narrat\\w*|films?|movies?|videos?|shorts?|stor(y|ies)|slop|influencers?|avatars?|bab(y|ies)|cats?|dogs?|animals?|edits?|remix(es)?|version|vocals?|singers?|rappers?|bands?|trailers?|images?|clips?|sings|singing|anime|horror|comics?|presenter|host|actors?|girls?|models?|tts|gen|generator|slideshow|reimagined)\\b|\\b(generated|made|created|produced|animated|written|voiced|narrated|composed)\\s+(entirely\\s+)?(by|with|using|via)\\s+(an?\\s+)?(ai|a\\.i\\.|artificial intelligence|chatgpt|gpt|sora|veo|midjourney|runway|kling|suno|udio|elevenlabs|stable diffusion|dall[\\s\\-]?e)\\b|\\bartificial intelligence (generated|created|made)\\b|[\\(\\[\\{]\\s*a\\.?i\\.?\\s*[\\)\\]\\}]|\\b(openai\\s+sora|sora\\s*ai|sora\\s*2|google\\s+veo|veo\\s*[23]|midjourney|runway\\s*(gen|ml)|kling\\s*ai|pika\\s*labs|hailuo|minimax\\s+video|luma\\s+(dream|ai)|suno\\s*ai|udio\\s*ai|stable\\s+diffusion|dall[\\s\\-]?e\\s*[23]?|elevenlabs|deepfakes?|text[\\s\\-]to[\\s\\-]video|image[\\s\\-]to[\\s\\-]video)\\b|#(ai|aiart|aigenerated|aivideo|aimusic|aianimation|aicover|aishorts|aistory|sora|soraai|veo|veo3|midjourney|suno|kling|klingai|runway|deepfake|stablediffusion)\\b)"
    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;
    move-result-object v0
    sput-object v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sText:Ljava/util/regex/Pattern;
    const-string v0, "(?iu)(\\ba\\.i\\.?|\\bai\\b|\\bai[a-z]*tv\\b|\\bsora\\s*ai\\b|\\bsuno\\b|\\bmidjourney\\b|\\bdeepfakes?\\b)"
    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;
    move-result-object v0
    sput-object v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sAuthor:Ljava/util/regex/Pattern;
    :cond_0
    return-void
.end method

.method private static keywordMatch(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)Z
    .locals 3
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->patterns()V
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, " \n "
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->title:Ljava/lang/String;
    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->deArrowTitle:Ljava/lang/String;
    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->description:Ljava/lang/String;
    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->secondTitle:Ljava/lang/CharSequence;
    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/CharSequence;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    sget-object v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sText:Ljava/util/regex/Pattern;
    invoke-virtual {v1, v0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;
    move-result-object v1
    invoke-virtual {v1}, Ljava/util/regex/Matcher;->find()Z
    move-result v1
    if-eqz v1, :cond_0
    const/4 v1, 0x1
    return v1
    :cond_0
    iget-object v0, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->author:Ljava/lang/String;
    if-nez v0, :cond_1
    const/4 v1, 0x0
    return v1
    :cond_1
    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v0
    sget-object v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sAuthor:Ljava/util/regex/Pattern;
    invoke-virtual {v1, v0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;
    move-result-object v1
    invoke-virtual {v1}, Ljava/util/regex/Matcher;->find()Z
    move-result v1
    return v1
.end method

# lowercase, letters and digits only; null if too short to match safely
.method public static loose(Ljava/lang/String;)Ljava/lang/String;
    .locals 3
    const/4 v1, 0x0
    if-nez p0, :cond_0
    return-object v1
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;
    move-result-object v0
    const-string v1, "[^\\p{L}\\p{N}]"
    const-string v2, ""
    invoke-virtual {v0, v1, v2}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    invoke-virtual {v0}, Ljava/lang/String;->length()I
    move-result v1
    const/4 v2, 0x6
    if-ge v1, v2, :cond_1
    const/4 v0, 0x0
    :cond_1
    return-object v0
.end method

.method private static addHandle(Ljava/lang/String;Ljava/util/HashSet;Ljava/util/HashSet;)V
    .locals 3
    invoke-virtual {p0}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;
    move-result-object v0
    invoke-virtual {p1, v0}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z
    invoke-static {v0}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->loose(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    if-eqz v1, :cond_0
    invoke-virtual {p2, v1}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z
    :cond_0
    const-string v1, "-[a-z0-9]{1,5}$"
    const-string v2, ""
    invoke-virtual {v0, v1, v2}, Ljava/lang/String;->replaceFirst(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    invoke-static {v1}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->loose(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    if-eqz v1, :cond_1
    invoke-virtual {p2, v1}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z
    :cond_1
    return-void
.end method

# parses list text (one channel per line: @handle, /@handle, URL, or UC... id) and publishes the sets
.method public static parse(Ljava/lang/String;)V
    .locals 11
    new-instance v0, Ljava/util/HashSet;
    invoke-direct {v0}, Ljava/util/HashSet;-><init>()V
    new-instance v1, Ljava/util/HashSet;
    invoke-direct {v1}, Ljava/util/HashSet;-><init>()V
    new-instance v2, Ljava/util/HashSet;
    invoke-direct {v2}, Ljava/util/HashSet;-><init>()V
    const-string v3, "UC[A-Za-z0-9_-]{22}"
    invoke-static {v3}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;
    move-result-object v3
    const-string v4, "@([^/?#\\s\"]+)"
    invoke-static {v4}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;
    move-result-object v4
    const-string v5, "\n"
    invoke-virtual {p0, v5}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;
    move-result-object v5
    array-length v6, v5
    const/4 v7, 0x0

    :goto_loop
    if-ge v7, v6, :end_loop
    aget-object v8, v5, v7
    add-int/lit8 v7, v7, 0x1
    invoke-virtual {v8}, Ljava/lang/String;->trim()Ljava/lang/String;
    move-result-object v8
    invoke-virtual {v8}, Ljava/lang/String;->length()I
    move-result v9
    if-eqz v9, :goto_loop
    const/4 v9, 0x0
    invoke-virtual {v8, v9}, Ljava/lang/String;->charAt(I)C
    move-result v9
    const/16 v10, 0x23
    if-eq v9, v10, :goto_loop
    const/16 v10, 0x21
    if-eq v9, v10, :goto_loop
    invoke-virtual {v3, v8}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;
    move-result-object v9
    invoke-virtual {v9}, Ljava/util/regex/Matcher;->find()Z
    move-result v10
    if-eqz v10, :no_id
    invoke-virtual {v9}, Ljava/util/regex/Matcher;->group()Ljava/lang/String;
    move-result-object v10
    invoke-virtual {v2, v10}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z
    :no_id
    invoke-virtual {v4, v8}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;
    move-result-object v9
    invoke-virtual {v9}, Ljava/util/regex/Matcher;->find()Z
    move-result v10
    if-eqz v10, :goto_loop
    const/4 v10, 0x1
    invoke-virtual {v9, v10}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;
    move-result-object v10
    invoke-static {v10, v0, v1}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->addHandle(Ljava/lang/String;Ljava/util/HashSet;Ljava/util/HashSet;)V
    goto :goto_loop

    :end_loop
    sput-object v2, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sIds:Ljava/util/HashSet;
    sput-object v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sHandles:Ljava/util/HashSet;
    sput-object v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sNames:Ljava/util/HashSet;
    return-void
.end method

.method public static readStream(Ljava/io/InputStream;)Ljava/lang/String;
    .locals 4
    new-instance v0, Ljava/io/ByteArrayOutputStream;
    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V
    const/16 v1, 0x4000
    new-array v1, v1, [B
    :goto_0
    invoke-virtual {p0, v1}, Ljava/io/InputStream;->read([B)I
    move-result v2
    if-ltz v2, :cond_done
    const/4 v3, 0x0
    invoke-virtual {v0, v1, v3, v2}, Ljava/io/ByteArrayOutputStream;->write([BII)V
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->size()I
    move-result v2
    const v3, 0x5b8d80
    if-le v2, v3, :goto_0
    :cond_done
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B
    move-result-object v1
    new-instance v2, Ljava/lang/String;
    const-string v3, "UTF-8"
    invoke-direct {v2, v1, v3}, Ljava/lang/String;-><init>([BLjava/lang/String;)V
    return-object v2
.end method

.method public static httpGet(Ljava/lang/String;)Ljava/lang/String;
    .locals 3
    new-instance v0, Ljava/net/URL;
    invoke-direct {v0, p0}, Ljava/net/URL;-><init>(Ljava/lang/String;)V
    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;
    move-result-object v0
    check-cast v0, Ljava/net/HttpURLConnection;
    const/16 v1, 0x3a98
    invoke-virtual {v0, v1}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V
    const/16 v1, 0x4e20
    invoke-virtual {v0, v1}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V
    const-string v1, "User-Agent"
    const-string v2, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
    invoke-virtual {v0, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    const-string v1, "Accept-Language"
    const-string v2, "en-US,en;q=0.9"
    invoke-virtual {v0, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    const-string v1, "Cookie"
    const-string v2, "SOCS=CAI; CONSENT=YES+1"
    invoke-virtual {v0, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    invoke-virtual {v0}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;
    move-result-object v1
    invoke-static {v1}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->readStream(Ljava/io/InputStream;)Ljava/lang/String;
    move-result-object v1
    invoke-virtual {v0}, Ljava/net/HttpURLConnection;->disconnect()V
    return-object v1
.end method

# downloads all lists; returns null on failure
.method public static downloadLists()Ljava/lang/String;
    .locals 7
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const/4 v1, 0x3
    sget-boolean v2, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sWarn:Z
    if-eqz v2, :dl_nowarn
    const/4 v1, 0x4
    :dl_nowarn
    new-array v1, v1, [Ljava/lang/String;
    const/4 v2, 0x0
    const-string v3, "https://raw.githubusercontent.com/Override92/AiSList/main/AiSList/aislist_blocklist.txt"
    aput-object v3, v1, v2
    const/4 v2, 0x1
    const-string v3, "https://raw.githubusercontent.com/mytmoto/youtube-ai-channel-list/main/list.txt"
    aput-object v3, v1, v2
    const/4 v2, 0x2
    const-string v3, "https://raw.githubusercontent.com/NikoboiNFTB/DeSlop/refs/heads/main/block/list.txt"
    aput-object v3, v1, v2
    array-length v2, v1
    const/4 v3, 0x4
    if-ne v2, v3, :dl_go
    const/4 v2, 0x3
    const-string v3, "https://raw.githubusercontent.com/Override92/AiSList/main/AiSList/aislist_warnlist.txt"
    aput-object v3, v1, v2
    :dl_go
    array-length v2, v1
    const/4 v3, 0x0
    :goto_dl
    if-ge v3, v2, :dl_done
    aget-object v4, v1, v3
    add-int/lit8 v3, v3, 0x1
    :try_start_0
    invoke-static {v4}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->httpGet(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v4
    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v4, "\n"
    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :goto_dl
    goto :goto_dl
    :dl_done
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->length()I
    move-result v5
    const/16 v6, 0x3e8
    if-ge v5, v6, :have_data
    const/4 v0, 0x0
    return-object v0
    :have_data
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

# background: load cached lists, refresh from GitHub every 12 hours
.method public static loadLists()V
    .locals 7
    :try_start_0
    invoke-static {}, Lcom/liskovsoft/sharedutils/prefs/GlobalPreferences;->context()Landroid/content/Context;
    move-result-object v0
    if-nez v0, :cond_ctx
    return-void
    :cond_ctx
    new-instance v1, Ljava/io/File;
    invoke-virtual {v0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;
    move-result-object v2
    const-string v3, "ai_channels.txt"
    invoke-direct {v1, v2, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    invoke-virtual {v1}, Ljava/io/File;->exists()Z
    move-result v2
    if-eqz v2, :no_cache
    new-instance v2, Ljava/io/FileInputStream;
    invoke-direct {v2, v1}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V
    invoke-static {v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->readStream(Ljava/io/InputStream;)Ljava/lang/String;
    move-result-object v2
    invoke-static {v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->parse(Ljava/lang/String;)V
    :no_cache
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J
    move-result-wide v2
    invoke-virtual {v1}, Ljava/io/File;->lastModified()J
    move-result-wide v4
    sub-long/2addr v2, v4
    const-wide/32 v4, 0x2932e00
    cmp-long v6, v2, v4
    if-ltz v6, :cond_fresh
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->downloadLists()Ljava/lang/String;
    move-result-object v2
    if-eqz v2, :cond_fresh
    new-instance v3, Ljava/io/FileOutputStream;
    invoke-direct {v3, v1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    const-string v4, "UTF-8"
    invoke-virtual {v2, v4}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B
    move-result-object v4
    invoke-virtual {v3, v4}, Ljava/io/FileOutputStream;->write([B)V
    invoke-virtual {v3}, Ljava/io/FileOutputStream;->close()V
    invoke-static {v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->parse(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :cond_fresh
    :cond_fresh
    return-void
.end method

.method private static ensureLists()V
    .locals 4
    sget-boolean v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sListStarted:Z
    if-nez v0, :cond_0
    const/4 v0, 0x1
    sput-boolean v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sListStarted:Z
    new-instance v0, Ljava/lang/Thread;
    new-instance v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Task;
    const/4 v2, 0x0
    const/4 v3, 0x0
    invoke-direct {v1, v2, v3, v3}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Task;-><init>(ILcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;Ljava/lang/String;)V
    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V
    :cond_0
    return-void
.end method

.method private static listMatch(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)Z
    .locals 3
    const/4 v2, 0x0
    sget-boolean v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sLists:Z
    if-nez v0, :cond_on
    return v2
    :cond_on
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->ensureLists()V
    sget-object v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sIds:Ljava/util/HashSet;
    sget-object v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sNames:Ljava/util/HashSet;
    if-eqz v0, :cond_none
    if-nez v1, :cond_have
    :cond_none
    return v2
    :cond_have
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->channelId:Ljava/lang/String;
    if-eqz v2, :cond_name
    invoke-virtual {v0, v2}, Ljava/util/HashSet;->contains(Ljava/lang/Object;)Z
    move-result v2
    if-eqz v2, :cond_name
    return v2
    :cond_name
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->author:Ljava/lang/String;
    invoke-static {v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->loose(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    if-nez v2, :cond_check
    const/4 v2, 0x0
    return v2
    :cond_check
    invoke-virtual {v1, v2}, Ljava/util/HashSet;->contains(Ljava/lang/Object;)Z
    move-result v2
    return v2
.end method

.method public static isAiContent(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)Z
    .locals 2
    const/4 v1, 0x0
    if-nez p0, :cond_0
    return v1
    :cond_0
    :try_start_0
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->isEnabled()Z
    move-result v0
    if-nez v0, :cond_1
    return v1
    :cond_1
    iget-boolean v0, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->isChapter:Z
    if-eqz v0, :cond_2
    return v1
    :cond_2
    invoke-static {p0}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->isMarked(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)Z
    move-result v0
    if-eqz v0, :cond_2b
    return v0
    :cond_2b
    sget-boolean v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sEnabled:Z
    if-eqz v0, :cond_3
    invoke-static {p0}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->keywordMatch(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)Z
    move-result v0
    if-eqz v0, :cond_3
    return v0
    :cond_3
    invoke-static {p0}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->listMatch(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)Z
    move-result v0
    return v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catch_0
    :catch_0
    return v1
.end method

# called when a video starts playing
.method public static onVideoLoaded(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)V
    .locals 4
    :try_start_0
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->load()V
    sget-boolean v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sLabel:Z
    if-eqz v0, :cond_ret
    if-eqz p0, :cond_ret
    iget-object v0, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->videoId:Ljava/lang/String;
    if-eqz v0, :cond_ret
    sget-object v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sLastChecked:Ljava/lang/String;
    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-nez v1, :cond_ret
    sput-object v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sLastChecked:Ljava/lang/String;
    new-instance v0, Ljava/lang/Thread;
    new-instance v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Task;
    const/4 v2, 0x1
    const/4 v3, 0x0
    invoke-direct {v1, v2, p0, v3}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Task;-><init>(ILcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;Ljava/lang/String;)V
    invoke-direct {v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :cond_ret
    :cond_ret
    return-void
.end method

# returns a reason if the watch page shows YouTube's AI disclosure or the owner's @handle is on a list
.method public static analyzePage(Ljava/lang/String;)Ljava/lang/String;
    .locals 6
    const-string v0, "Altered or synthetic content"
    invoke-virtual {p0, v0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v0
    if-eqz v0, :cond_hw
    const-string v0, "YouTube AI label"
    return-object v0
    :cond_hw
    const-string v0, "howThisWasMade"
    invoke-virtual {p0, v0}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I
    move-result v0
    if-ltz v0, :cond_owner
    invoke-virtual {p0}, Ljava/lang/String;->length()I
    move-result v1
    add-int/lit16 v2, v0, 0x1f40
    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I
    move-result v1
    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;
    move-result-object v0
    const-string v1, "Made with AI"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-nez v1, :cond_label
    const-string v1, "digitally generated"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-nez v1, :cond_label
    const-string v1, "AI-generated"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-nez v1, :cond_label
    const-string v1, "synthetic"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-eqz v1, :cond_owner
    :cond_label
    const-string v0, "YouTube AI label"
    return-object v0
    :cond_owner
    invoke-static {p0}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->descMatch(Ljava/lang/String;)Z
    move-result v0
    if-eqz v0, :cond_owner2
    const-string v0, "AI disclosed in description"
    return-object v0
    :cond_owner2
    sget-object v5, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sHandles:Ljava/util/HashSet;
    const/4 v4, 0x0
    if-nez v5, :cond_o1
    return-object v4
    :cond_o1
    const-string v0, "videoOwnerRenderer"
    invoke-virtual {p0, v0}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I
    move-result v0
    if-gez v0, :cond_o2
    return-object v4
    :cond_o2
    const-string v1, "\"canonicalBaseUrl\":\"/@"
    invoke-virtual {p0, v1, v0}, Ljava/lang/String;->indexOf(Ljava/lang/String;I)I
    move-result v1
    if-gez v1, :cond_o3
    return-object v4
    :cond_o3
    sub-int v2, v1, v0
    const/16 v3, 0x1770
    if-le v2, v3, :cond_o4
    return-object v4
    :cond_o4
    add-int/lit8 v1, v1, 0x16
    const/16 v2, 0x22
    invoke-virtual {p0, v2, v1}, Ljava/lang/String;->indexOf(II)I
    move-result v2
    if-gt v2, v1, :cond_o5
    return-object v4
    :cond_o5
    invoke-virtual {p0, v1, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;
    move-result-object v0
    const-string v1, "UTF-8"
    invoke-static {v0, v1}, Ljava/net/URLDecoder;->decode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    invoke-virtual {v0}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;
    move-result-object v0
    invoke-virtual {v5, v0}, Ljava/util/HashSet;->contains(Ljava/lang/Object;)Z
    move-result v0
    if-eqz v0, :cond_o6
    const-string v0, "community AI list"
    return-object v0
    :cond_o6
    return-object v4
.end method

# background: check the playing video
.method public static checkVideo(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)V
    .locals 4
    :try_start_0
    sget-boolean v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sLists:Z
    if-eqz v0, :cond_nolists
    sget-object v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sHandles:Ljava/util/HashSet;
    if-nez v0, :cond_nolists
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->loadLists()V
    :cond_nolists
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "https://www.youtube.com/watch?hl=en&gl=US&v="
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    iget-object v1, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->videoId:Ljava/lang/String;
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-static {v0}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->httpGet(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    invoke-static {v0}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->analyzePage(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    if-eqz v0, :cond_ret
    new-instance v1, Landroid/os/Handler;
    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;
    move-result-object v2
    invoke-direct {v1, v2}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V
    new-instance v2, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Task;
    const/4 v3, 0x2
    invoke-direct {v2, v3, p0, v0}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Task;-><init>(ILcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;Ljava/lang/String;)V
    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :cond_ret
    :cond_ret
    return-void
.end method

# main thread: block channel, notify, skip if still playing
.method public static onAiDetected(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;Ljava/lang/String;)V
    .locals 4
    :try_start_0
    invoke-static {}, Lcom/liskovsoft/sharedutils/prefs/GlobalPreferences;->context()Landroid/content/Context;
    move-result-object v0
    if-eqz v0, :cond_ret
    invoke-static {v0}, Lcom/liskovsoft/smartyoutubetv2/common/prefs/BlockedChannelData;->instance(Landroid/content/Context;)Lcom/liskovsoft/smartyoutubetv2/common/prefs/BlockedChannelData;
    move-result-object v1
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->channelId:Ljava/lang/String;
    invoke-virtual {p0}, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->getAuthor()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v1, v2, v3}, Lcom/liskovsoft/smartyoutubetv2/common/prefs/BlockedChannelData;->addChannel(Ljava/lang/String;Ljava/lang/String;)V
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "AI content detected ("
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v2, "). Channel blocked: "
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    const/4 v2, 0x1
    invoke-static {v0, v1, v2}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;
    move-result-object v1
    invoke-virtual {v1}, Landroid/widget/Toast;->show()V
    invoke-static {v0}, Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/PlaybackPresenter;->instance(Landroid/content/Context;)Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/PlaybackPresenter;
    move-result-object v0
    invoke-virtual {v0}, Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/PlaybackPresenter;->getVideo()Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;
    move-result-object v1
    if-eqz v1, :cond_ret
    iget-object v1, v1, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->videoId:Ljava/lang/String;
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->videoId:Ljava/lang/String;
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v1
    if-eqz v1, :cond_ret
    const-class v1, Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/controllers/VideoLoaderController;
    invoke-virtual {v0, v1}, Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/PlaybackPresenter;->getController(Ljava/lang/Class;)Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/listener/PlayerEventListener;
    move-result-object v0
    if-eqz v0, :cond_ret
    check-cast v0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/controllers/VideoLoaderController;
    invoke-virtual {v0}, Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/controllers/VideoLoaderController;->loadNext()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :cond_ret
    :cond_ret
    return-void
.end method

.method private static addToggle(Ljava/util/List;Ljava/lang/String;Ljava/lang/String;Z)V
    .locals 2
    new-instance v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;
    invoke-direct {v0, p2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;-><init>(Ljava/lang/String;)V
    invoke-static {p1, v0, p3}, Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/UiOptionItem;->from(Ljava/lang/CharSequence;Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionCallback;Z)Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionItem;
    move-result-object v1
    invoke-interface {p0, v1}, Ljava/util/List;->add(Ljava/lang/Object;)Z
    return-void
.end method

.method public static addOption(Ljava/util/List;)V
    .locals 3
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->load()V
    const-string v0, "Hide AI-generated content (keywords)"
    const-string v1, "hide_ai_content"
    sget-boolean v2, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sEnabled:Z
    invoke-static {p0, v0, v1, v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->addToggle(Ljava/util/List;Ljava/lang/String;Ljava/lang/String;Z)V
    const-string v0, "Hide channels on community AI lists"
    const-string v1, "ai_lists"
    sget-boolean v2, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sLists:Z
    invoke-static {p0, v0, v1, v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->addToggle(Ljava/util/List;Ljava/lang/String;Ljava/lang/String;Z)V
    const-string v0, "Also hide channels that are probably AI (stricter, may hide a few real creators)"
    const-string v1, "ai_warn"
    sget-boolean v2, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sWarn:Z
    invoke-static {p0, v0, v1, v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->addToggle(Ljava/util/List;Ljava/lang/String;Ljava/lang/String;Z)V
    const-string v0, "Check YouTube's AI label and the description when a video plays (skip and block channel)"
    const-string v1, "ai_label"
    sget-boolean v2, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sLabel:Z
    invoke-static {p0, v0, v1, v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->addToggle(Ljava/util/List;Ljava/lang/String;Ljava/lang/String;Z)V
    sget-object v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sMarkedRaw:Ljava/util/HashSet;
    if-eqz v0, :cond_nomark
    invoke-virtual {v0}, Ljava/util/HashSet;->size()I
    move-result v0
    if-eqz v0, :cond_nomark
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v2, "Unmark all channels you marked as AI ("
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v2, ")"
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    const-string v1, "clear_marked"
    const/4 v2, 0x0
    invoke-static {p0, v0, v1, v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->addToggle(Ljava/util/List;Ljava/lang/String;Ljava/lang/String;Z)V
    :cond_nomark
    return-void
.end method


# virtual methods
.method public onSelect(Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionItem;)V
    .locals 3
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->load()V
    iget-object v1, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->mKey:Ljava/lang/String;
    const-string v2, "clear_marked"
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-eqz v2, :cond_notclear
    new-instance v0, Ljava/util/HashSet;
    invoke-direct {v0}, Ljava/util/HashSet;-><init>()V
    invoke-static {v0}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->saveMarked(Ljava/util/HashSet;)V
    invoke-static {}, Lcom/liskovsoft/sharedutils/prefs/GlobalPreferences;->context()Landroid/content/Context;
    move-result-object v0
    const-string v1, "All channels you marked as AI were unmarked"
    invoke-static {v0, v1}, Lcom/liskovsoft/sharedutils/helpers/MessageHelpers;->showMessage(Landroid/content/Context;Ljava/lang/String;)V
    return-void
    :cond_notclear
    invoke-interface {p1}, Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionItem;->isSelected()Z
    move-result v0
    iget-object v1, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->mKey:Ljava/lang/String;
    const-string v2, "hide_ai_content"
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-eqz v2, :cond_a
    sput-boolean v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sEnabled:Z
    :cond_a
    const-string v2, "ai_lists"
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-eqz v2, :cond_b
    sput-boolean v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sLists:Z
    :cond_b
    const-string v2, "ai_label"
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-eqz v2, :cond_c
    sput-boolean v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sLabel:Z
    :cond_c
    const-string v2, "ai_warn"
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-eqz v2, :cond_c2
    sput-boolean v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sWarn:Z
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->refreshLists()V
    :cond_c2
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->prefs()Landroid/content/SharedPreferences;
    move-result-object v2
    if-eqz v2, :cond_d
    invoke-interface {v2}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v2
    invoke-interface {v2, v1, v0}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;
    move-result-object v2
    invoke-interface {v2}, Landroid/content/SharedPreferences$Editor;->apply()V
    :cond_d
    return-void
.end method


# ---- channels the user marked as AI ----
.method private static setMarkedRaw(Ljava/util/Set;)V
    .locals 7
    new-instance v0, Ljava/util/HashSet;
    invoke-direct {v0}, Ljava/util/HashSet;-><init>()V
    new-instance v1, Ljava/util/HashSet;
    invoke-direct {v1}, Ljava/util/HashSet;-><init>()V
    new-instance v2, Ljava/util/HashSet;
    invoke-direct {v2}, Ljava/util/HashSet;-><init>()V
    if-eqz p0, :done
    invoke-virtual {v0, p0}, Ljava/util/HashSet;->addAll(Ljava/util/Collection;)Z
    invoke-virtual {v0}, Ljava/util/HashSet;->iterator()Ljava/util/Iterator;
    move-result-object v3
    :loop
    invoke-interface {v3}, Ljava/util/Iterator;->hasNext()Z
    move-result v4
    if-eqz v4, :done
    invoke-interface {v3}, Ljava/util/Iterator;->next()Ljava/lang/Object;
    move-result-object v4
    check-cast v4, Ljava/lang/String;
    const-string v5, "\t"
    const/4 v6, -0x1
    invoke-virtual {v4, v5, v6}, Ljava/lang/String;->split(Ljava/lang/String;I)[Ljava/lang/String;
    move-result-object v4
    const/4 v5, 0x0
    aget-object v5, v4, v5
    invoke-virtual {v5}, Ljava/lang/String;->length()I
    move-result v6
    if-eqz v6, :no_id
    invoke-virtual {v1, v5}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z
    :no_id
    array-length v5, v4
    const/4 v6, 0x2
    if-lt v5, v6, :loop
    const/4 v5, 0x1
    aget-object v5, v4, v5
    invoke-static {v5}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->loose(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v5
    if-eqz v5, :loop
    invoke-virtual {v2, v5}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z
    goto :loop
    :done
    sput-object v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sMarkedIds:Ljava/util/HashSet;
    sput-object v2, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sMarkedNames:Ljava/util/HashSet;
    sput-object v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sMarkedRaw:Ljava/util/HashSet;
    return-void
.end method

.method private static saveMarked(Ljava/util/HashSet;)V
    .locals 3
    invoke-static {p0}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->setMarkedRaw(Ljava/util/Set;)V
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->prefs()Landroid/content/SharedPreferences;
    move-result-object v0
    if-eqz v0, :cond_0
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "marked"
    new-instance v2, Ljava/util/HashSet;
    invoke-direct {v2, p0}, Ljava/util/HashSet;-><init>(Ljava/util/Collection;)V
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putStringSet(Ljava/lang/String;Ljava/util/Set;)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V
    :cond_0
    return-void
.end method

.method public static isMarked(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)Z
    .locals 3
    const/4 v2, 0x0
    if-nez p0, :c0
    return v2
    :c0
    sget-object v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sMarkedIds:Ljava/util/HashSet;
    sget-object v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sMarkedNames:Ljava/util/HashSet;
    if-eqz v0, :none
    if-nez v1, :have
    :none
    return v2
    :have
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->channelId:Ljava/lang/String;
    if-eqz v2, :byname
    invoke-virtual {v0, v2}, Ljava/util/HashSet;->contains(Ljava/lang/Object;)Z
    move-result v2
    if-eqz v2, :byname
    return v2
    :byname
    invoke-virtual {p0}, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->getAuthor()Ljava/lang/String;
    move-result-object v2
    invoke-static {v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->loose(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    if-nez v2, :check
    const/4 v2, 0x0
    return v2
    :check
    invoke-virtual {v1, v2}, Ljava/util/HashSet;->contains(Ljava/lang/Object;)Z
    move-result v2
    return v2
.end method

.method public static setMarked(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;Z)V
    .locals 9
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->load()V
    new-instance v0, Ljava/util/HashSet;
    invoke-direct {v0}, Ljava/util/HashSet;-><init>()V
    sget-object v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sMarkedRaw:Ljava/util/HashSet;
    if-eqz v1, :c_copy
    invoke-virtual {v0, v1}, Ljava/util/HashSet;->addAll(Ljava/util/Collection;)Z
    :c_copy
    iget-object v1, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->channelId:Ljava/lang/String;
    invoke-virtual {p0}, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->getAuthor()Ljava/lang/String;
    move-result-object v2
    if-eqz p1, :unmark
    new-instance v3, Ljava/lang/StringBuilder;
    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V
    if-eqz v1, :c_noid
    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    :c_noid
    const-string v4, "\t"
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    if-eqz v2, :c_noname
    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    :c_noname
    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v0, v3}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z
    invoke-static {v0}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->saveMarked(Ljava/util/HashSet;)V
    return-void
    :unmark
    invoke-static {v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->loose(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v0}, Ljava/util/HashSet;->iterator()Ljava/util/Iterator;
    move-result-object v3
    :loop
    invoke-interface {v3}, Ljava/util/Iterator;->hasNext()Z
    move-result v4
    if-eqz v4, :done
    invoke-interface {v3}, Ljava/util/Iterator;->next()Ljava/lang/Object;
    move-result-object v4
    check-cast v4, Ljava/lang/String;
    const-string v5, "\t"
    const/4 v6, -0x1
    invoke-virtual {v4, v5, v6}, Ljava/lang/String;->split(Ljava/lang/String;I)[Ljava/lang/String;
    move-result-object v4
    if-eqz v1, :c_name
    const/4 v5, 0x0
    aget-object v5, v4, v5
    invoke-virtual {v1, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v5
    if-nez v5, :remove
    :c_name
    if-eqz v2, :loop
    array-length v5, v4
    const/4 v6, 0x2
    if-lt v5, v6, :c_name2
    goto :c_name3
    :c_name2
    goto :loop
    :c_name3
    const/4 v5, 0x1
    aget-object v5, v4, v5
    invoke-static {v5}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->loose(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v5
    invoke-virtual {v2, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v5
    if-eqz v5, :loop
    :remove
    invoke-interface {v3}, Ljava/util/Iterator;->remove()V
    goto :loop
    :done
    invoke-static {v0}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->saveMarked(Ljava/util/HashSet;)V
    return-void
.end method

.method public static appendMarkButton(Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/dialogs/menu/VideoMenuPresenter$VideoMenuCallback;)V
    .locals 3
    :try_start_0
    if-eqz p0, :ret
    if-eqz p1, :ret
    iget-boolean v0, p1, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->isChapter:Z
    if-nez v0, :ret
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->load()V
    invoke-static {p1}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->isMarked(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)Z
    move-result v0
    if-eqz v0, :c_mark
    const-string v1, "Unmark channel as AI"
    goto :c_item
    :c_mark
    const-string v1, "Mark channel as AI (hide everywhere)"
    :c_item
    new-instance v2, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Mark;
    invoke-direct {v2, p0, p1, p2, v0}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Mark;-><init>(Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/dialogs/menu/VideoMenuPresenter$VideoMenuCallback;Z)V
    invoke-static {v1, v2}, Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/UiOptionItem;->from(Ljava/lang/CharSequence;Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionCallback;)Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionItem;
    move-result-object v1
    invoke-virtual {p0, v1}, Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;->appendSingleButton(Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionItem;)V
    iget-object v0, p1, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->videoId:Ljava/lang/String;
    if-eqz v0, :ret
    const-string v1, "Report channel as AI (hide + send to community list)"
    new-instance v2, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Report;
    invoke-direct {v2, p0, p1, p2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Report;-><init>(Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/dialogs/menu/VideoMenuPresenter$VideoMenuCallback;)V
    invoke-static {v1, v2}, Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/UiOptionItem;->from(Ljava/lang/CharSequence;Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionCallback;)Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionItem;
    move-result-object v1
    invoke-virtual {p0, v1}, Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;->appendSingleButton(Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionItem;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :ret
    :ret
    return-void
.end method

# GitHub issue URL for AiSList's "Report AI Channel" process
.method public static buildReportUrl(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)Ljava/lang/String;
    .locals 5
    invoke-virtual {p0}, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->getAuthor()Ljava/lang/String;
    move-result-object v2
    if-nez v2, :have_name
    const-string v2, "channel"
    :have_name
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v3, "Add "
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v3, " to Blocklist"
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    const-string v3, "UTF-8"
    invoke-static {v0, v3}, Ljava/net/URLEncoder;->encode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    new-instance v1, Ljava/lang/StringBuilder;
    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V
    const-string v3, "- Channel: "
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    iget-object v3, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->channelId:Ljava/lang/String;
    if-eqz v3, :no_id
    const-string v4, "https://www.youtube.com/channel/"
    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v4, " ("
    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v4, ")"
    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    goto :id_done
    :no_id
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    :id_done
    const-string v3, "\n- Reason: AI-generated content (AI voice / generated visuals / generated script) - edit if you know more"
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v3, "\n- Evidence: https://www.youtube.com/watch?v="
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    iget-object v3, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->videoId:Ljava/lang/String;
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v3, "\n- Confidence level: high\n\nReported from RealTube (Android TV app, based on SmartTube)."
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v1
    const-string v3, "UTF-8"
    invoke-static {v1, v3}, Ljava/net/URLEncoder;->encode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v1
    new-instance v3, Ljava/lang/StringBuilder;
    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V
    const-string v4, "https://github.com/Override92/AiSList/issues/new?labels=new+channel&title="
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v4, "&body="
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v3
    return-object v3
.end method

# random per-install ID (rate limiting on the relay); nothing personal
.method public static deviceId()Ljava/lang/String;
    .locals 4
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->prefs()Landroid/content/SharedPreferences;
    move-result-object v0
    if-nez v0, :have
    const-string v1, "unknown-device"
    return-object v1
    :have
    const-string v1, "device_id"
    const/4 v2, 0x0
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    if-nez v2, :done
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;
    move-result-object v2
    invoke-virtual {v2}, Ljava/util/UUID;->toString()Ljava/lang/String;
    move-result-object v2
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v3
    invoke-interface {v3, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;
    move-result-object v3
    invoke-interface {v3}, Landroid/content/SharedPreferences$Editor;->apply()V
    :done
    return-object v2
.end method

# background thread: POST the report to the RealTube relay (files a GitHub issue for review)
.method public static sendReport(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)V
    .locals 5
    :try_start_0
    new-instance v0, Lorg/json/JSONObject;
    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V
    const-string v1, "channelId"
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->channelId:Ljava/lang/String;
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v1, "name"
    invoke-virtual {p0}, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->getAuthor()Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v1, "videoId"
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->videoId:Ljava/lang/String;
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    const-string v1, "device"
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->deviceId()Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;
    move-result-object v0
    const-string v1, "UTF-8"
    invoke-virtual {v0, v1}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B
    move-result-object v0
    new-instance v1, Ljava/net/URL;
    const-string v2, "https://ai-channel-list-relay.mytguy.workers.dev/report"
    invoke-direct {v1, v2}, Ljava/net/URL;-><init>(Ljava/lang/String;)V
    invoke-virtual {v1}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;
    move-result-object v1
    check-cast v1, Ljava/net/HttpURLConnection;
    const/16 v2, 0x3a98
    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V
    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V
    const-string v2, "POST"
    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V
    const/4 v2, 0x1
    invoke-virtual {v1, v2}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V
    const-string v2, "Content-Type"
    const-string v3, "application/json"
    invoke-virtual {v1, v2, v3}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    const-string v2, "User-Agent"
    const-string v3, "RealTube"
    invoke-virtual {v1, v2, v3}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;
    move-result-object v2
    invoke-virtual {v2, v0}, Ljava/io/OutputStream;->write([B)V
    invoke-virtual {v2}, Ljava/io/OutputStream;->close()V
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->getResponseCode()I
    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :ret
    :ret
    return-void
.end method

# force the community lists to download again (used when the warnlist toggle changes)
.method public static refreshLists()V
    .locals 4
    :try_start_0
    invoke-static {}, Lcom/liskovsoft/sharedutils/prefs/GlobalPreferences;->context()Landroid/content/Context;
    move-result-object v0
    if-eqz v0, :ret
    new-instance v1, Ljava/io/File;
    invoke-virtual {v0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;
    move-result-object v2
    const-string v3, "ai_channels.txt"
    invoke-direct {v1, v2, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    const-wide/16 v2, 0x0
    invoke-virtual {v1, v2, v3}, Ljava/io/File;->setLastModified(J)Z
    const/4 v0, 0x0
    sput-boolean v0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sListStarted:Z
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->ensureLists()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :ret
    :ret
    return-void
.end method

# true when the video's description openly says it was made with AI
.method public static descMatch(Ljava/lang/String;)Z
    .locals 4
    const/4 v3, 0x0
    const-string v0, "\"shortDescription\":\""
    invoke-virtual {p0, v0}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I
    move-result v0
    if-gez v0, :have
    return v3
    :have
    add-int/lit8 v0, v0, 0x14
    invoke-virtual {p0}, Ljava/lang/String;->length()I
    move-result v1
    add-int/lit16 v2, v0, 0x1388
    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I
    move-result v1
    if-gt v1, v0, :sub
    return v3
    :sub
    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;
    move-result-object v0
    const-string v1, "\",\""
    invoke-virtual {v0, v1}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I
    move-result v1
    if-lez v1, :pat
    invoke-virtual {v0, v3, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;
    move-result-object v0
    :pat
    const-string v1, "\\n"
    const-string v2, " "
    invoke-virtual {v0, v1, v2}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;
    move-result-object v0
    sget-object v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sDesc:Ljava/util/regex/Pattern;
    if-nez v1, :match
    const-string v1, "(?iu)(\\b(is|are|was|were|fully|entirely|completely|100%)\\s+ai[\\s\\-]?generated\\b|\\b(generated|made|created|produced|animated|voiced|narrated|composed|edited|written)\\s+(entirely\\s+|fully\\s+|completely\\s+)?(by|with|using|via)\\s+(an?\\s+)?(ai|a\\.i\\.|artificial intelligence|sora|veo|midjourney|runway|kling|suno|udio|elevenlabs|hailuo|pika|luma|stable diffusion|dall[\\s\\-]?e)\\b|#(aigenerated|aiart|aivideo|aimusic|aianimation|aishorts|aistory|aicover|aiartwork|soraai|veo3|klingai|sunoai|midjourney|aislop)\\b|\\b(ai|artificial intelligence)\\s+(voice|narration|voiceover|voice-over|visuals|images|footage)\\s+(used|by|from)\\b|\\bcontains\\s+ai[\\s\\-]?generated\\b)"
    invoke-static {v1}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;
    move-result-object v1
    sput-object v1, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sDesc:Ljava/util/regex/Pattern;
    :match
    invoke-virtual {v1, v0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;
    move-result-object v0
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->find()Z
    move-result v0
    return v0
.end method
