.class public Lnl/rarevogel/graffiti/Chrome;
.super Landroid/webkit/WebChromeClient;

.field private a:Lnl/rarevogel/graffiti/MainActivity;

.method public constructor <init>(Lnl/rarevogel/graffiti/MainActivity;)V
    .locals 0
    invoke-direct {p0}, Landroid/webkit/WebChromeClient;-><init>()V
    iput-object p1, p0, Lnl/rarevogel/graffiti/Chrome;->a:Lnl/rarevogel/graffiti/MainActivity;
    return-void
.end method

.method public onShowFileChooser(Landroid/webkit/WebView;Landroid/webkit/ValueCallback;Landroid/webkit/WebChromeClient$FileChooserParams;)Z
    .locals 4
    iget-object v0, p0, Lnl/rarevogel/graffiti/Chrome;->a:Lnl/rarevogel/graffiti/MainActivity;
    iget-object v1, v0, Lnl/rarevogel/graffiti/MainActivity;->cb:Landroid/webkit/ValueCallback;
    if-eqz v1, :fresh
    const/4 v2, 0x0
    invoke-interface {v1, v2}, Landroid/webkit/ValueCallback;->onReceiveValue(Ljava/lang/Object;)V
    :fresh
    iput-object p2, v0, Lnl/rarevogel/graffiti/MainActivity;->cb:Landroid/webkit/ValueCallback;
    invoke-virtual {p3}, Landroid/webkit/WebChromeClient$FileChooserParams;->createIntent()Landroid/content/Intent;
    move-result-object v1
    const-string v2, "*/*"
    invoke-virtual {v1, v2}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;
    const-string v2, "android.intent.extra.ALLOW_MULTIPLE"
    const/4 v3, 0x1
    invoke-virtual {v1, v2, v3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Z)Landroid/content/Intent;
    const/16 v2, 0x2a
    :try_start
    invoke-virtual {v0, v1, v2}, Lnl/rarevogel/graffiti/MainActivity;->startActivityForResult(Landroid/content/Intent;I)V
    :try_end
    .catch Ljava/lang/Exception; {:try_start .. :try_end} :fail
    const/4 v2, 0x1
    return v2
    :fail
    const/4 v1, 0x0
    iput-object v1, v0, Lnl/rarevogel/graffiti/MainActivity;->cb:Landroid/webkit/ValueCallback;
    const/4 v2, 0x0
    return v2
.end method
