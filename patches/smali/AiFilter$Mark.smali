.class final Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Mark;
.super Ljava/lang/Object;
.source "AiFilter.java"

# interfaces
.implements Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionCallback;

# instance fields
.field private final mDialog:Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;
.field private final mVideo:Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;
.field private final mCallback:Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/dialogs/menu/VideoMenuPresenter$VideoMenuCallback;
.field private final mMarked:Z

# direct methods
.method constructor <init>(Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/dialogs/menu/VideoMenuPresenter$VideoMenuCallback;Z)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Mark;->mDialog:Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;
    iput-object p2, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Mark;->mVideo:Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;
    iput-object p3, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Mark;->mCallback:Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/dialogs/menu/VideoMenuPresenter$VideoMenuCallback;
    iput-boolean p4, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Mark;->mMarked:Z
    return-void
.end method

# virtual methods
.method public onSelect(Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionItem;)V
    .locals 5
    :try_start_0
    iget-object v0, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Mark;->mVideo:Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;
    iget-boolean v1, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Mark;->mMarked:Z
    xor-int/lit8 v2, v1, 0x1
    invoke-static {v0, v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->setMarked(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;Z)V
    invoke-static {}, Lcom/liskovsoft/sharedutils/prefs/GlobalPreferences;->context()Landroid/content/Context;
    move-result-object v3
    new-instance v4, Ljava/lang/StringBuilder;
    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V
    if-eqz v1, :c_marked
    const-string v2, "Channel unmarked as AI: "
    goto :c_msg
    :c_marked
    const-string v2, "Channel marked as AI and hidden: "
    :c_msg
    invoke-virtual {v4, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;->getAuthor()Ljava/lang/String;
    move-result-object v2
    invoke-virtual {v4, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v2
    invoke-static {v3, v2}, Lcom/liskovsoft/sharedutils/helpers/MessageHelpers;->showMessage(Landroid/content/Context;Ljava/lang/String;)V
    if-nez v1, :c_close
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Mark;->mCallback:Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/dialogs/menu/VideoMenuPresenter$VideoMenuCallback;
    if-eqz v2, :c_close
    const/4 v3, 0x2
    invoke-interface {v2, v0, v3}, Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/dialogs/menu/VideoMenuPresenter$VideoMenuCallback;->onItemAction(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;I)V
    :c_close
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Mark;->mDialog:Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;
    invoke-virtual {v2}, Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;->closeDialog()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :ret
    :ret
    return-void
.end method
