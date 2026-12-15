.class final Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Report;
.super Ljava/lang/Object;
.source "AiFilter.java"

# interfaces
.implements Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionCallback;

# instance fields
.field private final mDialog:Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;
.field private final mVideo:Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;

# direct methods
.method constructor <init>(Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Report;->mDialog:Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;
    iput-object p2, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Report;->mVideo:Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;
    return-void
.end method

# virtual methods
.method public onSelect(Lcom/liskovsoft/smartyoutubetv2/common/app/models/playback/ui/OptionItem;)V
    .locals 4
    :try_start_0
    iget-object v0, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Report;->mDialog:Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;
    invoke-virtual {v0}, Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;->getContext()Landroid/content/Context;
    move-result-object v1
    invoke-virtual {v0}, Lcom/liskovsoft/smartyoutubetv2/common/app/presenters/AppDialogPresenter;->closeDialog()V
    if-nez v1, :have_ctx
    invoke-static {}, Lcom/liskovsoft/sharedutils/prefs/GlobalPreferences;->context()Landroid/content/Context;
    move-result-object v1
    :have_ctx
    iget-object v2, p0, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter$Report;->mVideo:Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;
    invoke-static {v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/AiFilter;->buildReportUrl(Lcom/liskovsoft/smartyoutubetv2/common/app/models/data/Video;)Ljava/lang/String;
    move-result-object v2
    const-string v3, "UTF-8"
    invoke-static {v2, v3}, Ljava/net/URLEncoder;->encode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-static {v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/Utils;->toQrCodeLink(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    const-string v3, "&size=500x500"
    invoke-virtual {v2, v3}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v2
    invoke-static {v1, v2}, Lcom/liskovsoft/smartyoutubetv2/common/utils/Utils;->openLink(Landroid/content/Context;Ljava/lang/String;)V
    const-string v2, "Scan the QR code with your phone, review the report and press Submit on GitHub"
    invoke-static {v1, v2}, Lcom/liskovsoft/sharedutils/helpers/MessageHelpers;->showMessage(Landroid/content/Context;Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :ret
    :ret
    return-void
.end method
