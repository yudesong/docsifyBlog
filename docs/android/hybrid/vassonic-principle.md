---
title: VasSonic 原理剖析
---

X-Sonic Web提速框架，打包了包括客户端webview拦截，webview预加载，离线包，SSR直出+Diff数据更新，灰度策略，子资源预加载，性能监控上报，客户端CSR等一整套Web加速解决方案，提供了全面、稳定、便捷的Web加速能力，有效地减少页面启动白屏时间，提高页面秒开率和页面打开成功率，优化用户体验，减少用户流失。目前已经在Q音会员中心、主题中心等多个页面使用，后续将覆盖受阻弹窗、歌曲购买等更多页面。



## 简介 & 使用

**集成**

1. sdk接入方式: 在模块的build.gradle文件里面加入 `implementation 'com.tencent.sonic:sdk:3.0.0-alpha'`

2. 创建一个类继承SonicRuntime, SonicRuntime类主要提供sonic运行时环境，包括Context、用户UA、ID(用户唯一标识，存放数据时唯一标识对应用户)等等信息。
3. 创建一个类继承SonicSessionClient, SonicSessionClient主要负责跟webView的通信，比如调用webView的loadUrl、loadDataWithBaseUrl等方法。

4. 启动Sonic引擎。



1. 初始化SonicEngine引擎

```
SonicEngine.createInstance(new SonicRuntimeImpl(getApplication()), new SonicConfig.Builder().build());
```

SonicRuntime：主要包含系统的一些基本信息：Context、UserAgent、ID、Cache路径、Cookie等相关操作。

SonicRuntimeImpl：继承SonicRuntime，用于用户自定义UA、Cache缓存路径、Cookie操作。

SonicConfig：采用构建模式，全局参数配置集合。定义最大预加载Session数量、缓存过期时间等

createInstance函数：最终其实就是创建一个SonicEngine单例对象


2. 预加载ProLoad

```
SonicEngine.getInstance().preCreateSession(DEMO_URL, sessionConfigBuilder.build())
 ---> String makeSessionId(String url, boolean isAccountRelated)
 ---> SonicSession internalCreateSession(String sessionId, String url, SonicSessionConfig sessionConfig)
```

DEMO_URL： 需要预加载的URL

SonicSessionConfig： 是Session的配置项，包含HTTP(S)连接、读超时、请求头Header、缓存连接器、Connection拦截器等。

preCreateSession函数：根据外面传入的URL生成一个唯一的sessionId, 为这个sessionId新建SonicSession，并加入preloadSessionPool 池中管理。


3. 绑定WebView

```
SonicSessionClientImpl sonicSessionClient = null;
sonicSession = SonicEngine.getInstance().createSession(url, sessionConfigBuilder.build()); // 1. 创建sonicSession
sonicSession.bindClient(sonicSessionClient = new SonicSessionClientImpl()); // 2. 互绑sonicSessionClient
sonicSessionClient.bindWebView(webView); // 3. sonicSessionClient绑定WebView
sonicSessionClient.clientReady(); // 4. 调用sonicSession.onClientReady方法
```

SonicSessionClient: 内部持有SonicSession对象引用，并实现了双向绑定。

SonicSessionClientImpl： 集继了SonicSessionClient，持有WebView对象的引用。

4. SonicSession 运行

```
public void start() {
    sessionState.compareAndSet(STATE_NONE, STATE_RUNNING)
    runSonicFlow(true); ---> 线程池中执行 （true表示首次请求）
    notifyStateChange(STATE_NONE, STATE_RUNNING, null);
}

private void runSonicFlow(boolean firstRequest) {
    String cacheHtml = null;
		SonicDataHelper.SessionData sessionData;
    sessionData = getSessionData(firstRequest); // 根据sessionId去数据库查询缓存
		if (firstRequest) {
        cacheHtml = SonicCacheInterceptor.getSonicCacheData(this);
        handleFlow_LoadLocalCache(cacheHtml);
    }
}
```
