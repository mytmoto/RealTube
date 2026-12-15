.class final Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Report;
.super Ljava/lang/Object;
.source "AiFilter.java"

# interfaces
.implements Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionCallback;

# instance fields
.field private final mDialog:Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;
.field private final mVideo:Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;
.field private final mCallback:Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/dialogs/menu/VideoMenuPresenter$VideoMenuCallback;

# direct methods
.method constructor <init>(Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/dialogs/menu/VideoMenuPresenter$VideoMenuCallback;)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Report;->mDialog:Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;
    iput-object p2, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Report;->mVideo:Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;
    iput-object p3, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Report;->mCallback:Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/dialogs/menu/VideoMenuPresenter$VideoMenuCallback;
    return-void
.end method

# virtual methods
# one click: hide the channel locally, send the report in the background, say thanks
.method public onSelect(Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionItem;)V
    .locals 5
    :try_start_0
    iget-object v0, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Report;->mVideo:Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;
    invoke-static {v0}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->isMarked(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)Z
    move-result v1
    if-nez v1, :marked
    const/4 v1, 0x1
    invoke-static {v0, v1}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->setMarked(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;Z)V
    :marked
    invoke-static {}, Lcom/liskovsoft/sharedutils/prefs/GlobalPreferences;->context()Landroid/content/Context;
    move-result-object v3
    iget-object v1, v0, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->channelId:Ljava/lang/String;
    if-nez v1, :send
    const-string v2, "Channel hidden. Couldn't send the report (channel ID unknown)."
    goto :msg
    :send
    new-instance v1, Ljava/lang/Thread;
    new-instance v2, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Task;
    const/4 v4, 0x3
    const/4 p1, 0x0
    invoke-direct {v2, v4, v0, p1}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Task;-><init>(ILcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;Ljava/lang/String;)V
    invoke-direct {v1, v2}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V
    invoke-virtual {v1}, Ljava/lang/Thread;->start()V
    const-string v2, "Reported as AI, thanks! Channel hidden and sent for review."
    :msg
    invoke-static {v3, v2}, Lcom/liskovsoft/sharedutils/helpers/MessageHelpers;->showMessage(Landroid/content/Context;Ljava/lang/String;)V
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Report;->mCallback:Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/dialogs/menu/VideoMenuPresenter$VideoMenuCallback;
    if-eqz v2, :close
    const/4 v3, 0x2
    invoke-interface {v2, v0, v3}, Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/dialogs/menu/VideoMenuPresenter$VideoMenuCallback;->onItemAction(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;I)V
    :close
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Report;->mDialog:Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;
    invoke-virtual {v2}, Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;->closeDialog()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :ret
    :ret
    return-void
.end method
