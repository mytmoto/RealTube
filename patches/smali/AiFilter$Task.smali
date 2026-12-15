.class final Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Task;
.super Ljava/lang/Object;
.source "AiFilter.java"

# interfaces
.implements Ljava/lang/Runnable;

# instance fields
.field private final mMode:I
.field private final mVideo:Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;
.field private final mReason:Ljava/lang/String;

# direct methods
.method constructor <init>(ILcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;Ljava/lang/String;)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput p1, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Task;->mMode:I
    iput-object p2, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Task;->mVideo:Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;
    iput-object p3, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Task;->mReason:Ljava/lang/String;
    return-void
.end method

# virtual methods
.method public run()V
    .locals 3
    iget v0, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Task;->mMode:I
    iget-object v1, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Task;->mVideo:Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Task;->mReason:Ljava/lang/String;
    if-nez v0, :cond_1
    invoke-static {}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->loadLists()V
    return-void
    :cond_1
    const/4 p0, 0x1
    if-ne v0, p0, :cond_2
    invoke-static {v1}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->checkVideo(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)V
    return-void
    :cond_2
    const/4 p0, 0x3
    if-ne v0, p0, :cond_3
    invoke-static {v1}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->sendReport(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)V
    return-void
    :cond_3
    invoke-static {v1, v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->onAiDetected(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;Ljava/lang/String;)V
    return-void
.end method
