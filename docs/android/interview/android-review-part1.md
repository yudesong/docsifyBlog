---
title: Android部分复习上
tags: Android
---

## 一、Android系统

### 1.1 Android 系统启动流程

<img src="https://user-gold-cdn.xitu.io/2018/8/23/16565f025a02dc95?w=1690&h=1537&f=jpeg&s=197767" style="zoom: 50%;" />

当手机处于关机状态时，长按开机键开机，会引导芯片开始从固化在Rom里预设的代码开始执行，然后加载引导程序到RAM, 对硬件做一下检查之后启动Linux内核。

- 启动`swapper`进程（pid=0），这是系统初始化过程kernel创建的第一个进程，用于初始化进程管理、内存管理、加载`Display`、`Camera`、`Binder`等驱动相关工作
- 启动`kthreadd`进程，这是`Linux`系统的内核进程，会创建内核工作线程`kworkder`、软中断线程`ksoftirqd`和`thermal`等内核守护进程。`kthreadd`是所有内核进程的鼻祖。

**Init进程是Linux系统中用户空间的第一个进程，PID=1。其主要工作：**

- 创建和挂载启动所需要的文件和目录 
- 初始化和启动属性服务（共享内存）
- 解析init.rc配置文件，并且启动了Zygote进程、`ServiceManager`（Binder服务管家）、`bootanim`（开机动画）、installd

**Zygote进程**： 由`Init`进程通过解析`init.rc`文件通过fork生成，`Zygote`是Android系统的第一个Java进程，是所有Java进程的父进程。主要包含：

- 加载虚拟机
- 注册JNI函数
- 通过JNI调用加载ZygoteInit类，注册Zygote Socket服务端套接字
- 提前加载类preloadClasses
- 提前加载资源preloadResouces

**System Server进程**： 是由Zygote进程fork而来，`System Server是Zygote孵化的第一个进程`，System Server负责启动和管理整个Java Framework，包含ActivityManager，WindowManager，PackageManager，PowerManager等服务。

- **ActivityManagerService** : 管理所有应用程序的四大组件信息
- **WindowManagerService**  ： 管理各个窗口，隐藏，显示等
- **PackageManagerService** ：管理跟踪所有应用APK，安装，解析，控制权限等

**ServiceManager进程**： 由init进程通过解析init.rc文件fork创建的，Binder IPC通信过程中的守护进程，本身也是一个Binder服务主要包括：

- 打开binder驱动：binder_open；
- 注册成为binder服务的大管家：binder_become_context_manager；
- 进入无限循环，处理client端发来的请求：binder_loop；

**SurfaceFlinger** ： 是由init进程创建的，运行在独立的SurfaceFlinger进程。Android应用程序 必须跟SurfaceFlinger进程交互，才能完成将应用UI绘制到frameBuffer(帧缓冲区)。这个交互便涉及到进程间的通信，采用的Binder IPC方式，名为”SurfaceFlinger”的Binder服务端运行在SurfaceFlinger进程。

**问题一： 怎么解决系统服务之间的相互依赖**

> 首先系统服务不可能运行在systemProcess进程的主线程中。因为这么多系统服务如果都是运行在主线程中的话，肯定会发生阻塞。

1. 分批启动 AMS、PMS、PKMS
2. 分阶段启动

**问题二：桌面启动**

**AMS服务就绪的时候就会去调用systemReady 函数，就会去启动桌面Activity**，通过PMS查询已经安装的应用，显示在桌面上。

**问题三：Android 系统启动**

1. zygote 启动流程
2. systemService 启动
3. 启动桌面

### 1.2 Activity 启动流程

<img src="https://raw.githubusercontent.com/jeanboydev/Android-ReadTheFuckingSourceCode/master/resources/images/android/android_activity/activity_start.jpg" alt="Activity 启动过程" style="zoom:67%;" />

- **Launcher —> AMS** : Instrumentation主要用来监控应用程序和系统的交互，调用它的execStartActivity方法，在该方法中获取AMS的代理对象，调用startActivity，即binder通信，跨进程进入AMS所在进程SystemServer，调用AMS的startActivity方法
- **AMS —> ApplicationThread** : 这个过程涉及的类和方法相对较多，但主要完成下面几件事：
  - 会调用到resolveActivity()，借助PackageManager来查询系统中所有符合要求的Activity，当存在多个满足条件的Activity则会弹框让用户来选择

  - 获取调用者的Pid、Uid信息，创建ActivityRecord对象，并检查是否运行App切换，然后再处理mPendingActivityLaunches中的activity

  - 为Activity找到或创建新的Task对象，设置flags信息

  - 当没有处于非finishing状态的Activity，则直接回到桌面； 否则，当mResumedActivity不为空则执行`startPausingLocked`()暂停该activity;然后再进入`startSpecificActivityLocked`()环节

  - 当目标进程已存在则直接进入下一步流程，当进程不存在则创建进程，经过层层调用还是会进入下一步流程

  - system_server进程利用的ATP(Binder Client)，经过Binder，程序接下来进入目标进程
 - **ActivityThread启动Activity的过程** ： scheduleLaunchActivity通过sendMessage向H类发送类型为LAUNCH_ACTIVITY的消息，H类的handleMessage方法，处理消息，调用ActivityThread的handleLaunchActivity，接着调用performLaunchActivity，又回到应用程序与系统交互的监控类Instrumentation，调用它的callActivityOnCreate方法，接着调用Activity的performCreate方法和onCreate方法，正式进入Activity的生命周期方法，启动Activity

**Application 启动过程**

在 app 进程中，收到 BIND_APPLICATION_TRANSACTION 命令后调用 ActivityThread.bindApplication()。

```Java
ActivityThread.bindApplication()
//缓存 Service，初始化 AppBindData，发送消息 H.BIND_APPLICATION。
```

ApplicationThreadProxy.bindApplication(…) 会传来这个应用的一些信息，如ApplicationInfo，Configuration 等，在 ApplicationThread.bindApplication 里会待信息封装成AppBindData，通过

```Java
sendMessage(H.BIND_APPLICATION, data)
```

将信息放到应用里的消息队列里，通过 Handler 消息机制，在 ActivityThread.handleMeaasge 里处理 H.BIND_APPLICATION 的信息，调用 AplicationThread.handleBindApplication。

```Java
handleBindApplication(AppBindData data) {
    Process.setArgV0(data.processName);//设置进程名
    ...
    //初始化 mInstrumentation
    if(data.mInstrumentation != null) {
        mInstrumentation = (Instrumentation) cl.loadClass(data.instrumentationName.getClassName()).newInstance();
    } else {
        mInstrumentation = new Instrumentation();
    }
    //创建Application，data.info 是个 LoadedApk 对象。
    Application app = data.info.makeApplication(data.restrictedBackupMode, null);
    mInitialApplication = app;
    //调用 Application 的 onCreate()方法。
    mInstrumentation.callApplicationOnCreate(app);
}

public Application makeApplication(boolean forceDefaultAppClass,Instrumentation instrumentation) {
    if (mApplication != null) {   
       return mApplication;
    }
    String appClass = mApplicationInfo.className;
    java.lang.ClassLoader cl = getClassLoader();
    
    //此时新建一个 Application 的 ContextImpl 对象，
    ContextImpl appContext = ContextImpl.createAppContext(mActivityThread, this);
    
    //通过在 handleBindApplication 创建的 mInstrumentation 对象新建一个 Application 对象，同时进行 attach。
    app = mActivityThread.mInstrumentation.newApplication(cl, appClass, appContext);
    appContext.setOuterContext(app);
}

//设置进程名，获取 LoadedApk 对象，创建 ContextImpl 上下文
//LoadedApk.makeApplication() 创建 Application 对象，调用 Application.onCreate() 方法。
```

Instrumentation：

```Java
public Application newApplication(ClassLoader cl, String className, Context context) {    
    return newApplication(cl.loadClass(className), context);
}
Instrumentation类：
static public Application newApplication(Class<?> clazz, Context context)  {
    //实例化 Application
    Application app = (Application)clazz.newInstance();     
    
    // Application 和 context绑定
    app.attach(context);    
    return app;
}
//attach 就是将新建的 ContextImpl 赋值到 mBase，这个 ContextImpl 对象就是所有Application 内 Context 的具体实现，同时赋值一些其他的信息如 mLoadedApk。
final void attach(Context context) {    
    mBase = base;  
    mLoadedApk = ContextImpl.getImpl(context).mPackageInfo;
}
```

这时 Application 就创建好了，这点很重要，很多资料里说 Application 是在performLaunchActivity() 里创建的，因为 performLaunchActivity() 也有mInstrumentation.newApplication 这个调用，newApplication() 函数中可看出会先判断是否以及创建了 Application，如果之前已经创建，就返回已创建的 Application 对象。

**Activity启动过程**

上面 fork 进程时会发送 SCHEDULE_LAUNCH_ACTIVITY_TRANSACTION 命令，在 app 进程中，收到 SCHEDULE_LAUNCH_ACTIVITY_TRANSACTION 命令后调用 ApplicationThread.scheduleLaunchActivity()。

```Java
ApplicationThread.scheduleLaunchActivity()
//发送消息 H.LAUNCH_ACTIVITY。

sendMessage(H.LAUNCH_ACTIVITY, r);

ActivityThread.handleLaunchActivity()
//最终回调目标 Activity 的 onConfigurationChanged()，初始化 WindowManagerService。
//调用 ActivityThread.performLaunchActivity()

ActivityThread.performLaunchActivity() {
    //类似 Application 的创建过程，通过 classLoader 加载到 activity.
    activity = mInstrumentation.newActivity(classLoader, 
               component.getClassName(), r.intent);
    //因为 Activity 有界面，所以其 Context 是 ContextThemeWrapper 类型，但实现类仍是ContextImpl.
    Context appContext = createBaseContextForActivity(r, activity);
    activity.attach(context,mInstrumentation,application,...);
    //与 Window 进行关联
    
    //attach 后调用 activity 的 onCreate()方法。
    mInstrumentation.callActivityOnCreate(activity,...)
    
}
//在ActivityThread.handleLaunchActivity里，接着调用

Activity.performCreate() -> onCreate()
//最终回调目标 Activity 的 onCreate()。

Activity.setContentView()
//设置 layout 布局

ActivityThread.performResumeActivity()
//最终回调目标 Activity 的 onResume()。
```

**Activity.onCreate()**

会执行 setContentView() 方法将我们写的 Layout 布局页面设置给 Activity。

Activity.setContentView()：
```Java
public void setContentView(@LayoutRes int layoutResID) {
    getWindow().setContentView(layoutResID);        
    initWindowDecorActionBar();    
}
```

PhoneWindow.setContentView()：
```Java
public void setContentView(int layoutResID) {
 	//mContentParent是ViewGroup
    //我们的setContentView设置的布局实际就是被添加到该容器中 
    //它是我们添加布局文件的直接根视图
    if (mContentParent == null) {
        //mContentParent默认为null
        //安装当前DecorView
        installDecor();
    } else if (!hasFeature(FEATURE_CONTENT_TRANSITIONS)) {
        mContentParent.removeAllViews();
    }
    //透明的
    if (hasFeature(FEATURE_CONTENT_TRANSITIONS)) {
        final Scene newScene = Scene.getSceneForLayout(mContentParent, layoutResID,getContext());
        transitionTo(newScene);
    } else {
        //解析布局资源，添加到mContentParent
        mLayoutInflater.inflate(layoutResID, mContentParent);
    }
    mContentParent.requestApplyInsets();
    final Callback cb = getCallback();
    if (cb != null && !isDestroyed()) {
        //回调Activity的onContentChanged方法
        cb.onContentChanged();
    }
    //表示已经设置过布局
    //如果此时使用requestFeature则会抛出异常
    mContentParentExplicitlySet = true;
}
```
PhoneWindow.installDecor()：
```Java
private void installDecor() {    
	//根据不同的 Theme，创建不同的 DecorView，DecorView 是一个 FrameLayout 
    mForceDecorInstall = false;
    //mDecor是DecorView，继承自FrameLayout
    if (mDecor == null) {
        //为当前Window创建DecorView
        mDecor = generateDecor(-1);
        mDecor.setDescendantFocusability(ViewGroup.FOCUS_AFTER_DESCENDANTS);
        mDecor.setIsRootNamespace(true);
        if (!mInvalidatePanelMenuPosted && mInvalidatePanelMenuFeatures != 0) {
            mDecor.postOnAnimation(mInvalidatePanelMenuRunnable);
        }
    } else {
        mDecor.setWindow(this);
    }
    //mContentParent默认为null
    if (mContentParent == null) {
        //找到当前主题布局中，内容的父容器
        mContentParent = generateLayout(mDecor);

        // Set up decor part of UI to ignore fitsSystemWindows if appropriate.
        mDecor.makeOptionalFitsSystemWindows();
       //... 省略
	}
}

protected DecorView generateDecor(int featureId) {
    Context context;
    //mUseDecorContext构造方法中默认置为true
    //表示使用DecorContext山下文
    if (mUseDecorContext) {
        Context applicationContext = getContext().getApplicationContext();
        if (applicationContext == null) {
            context = getContext();
        } else {
            //使用DecorContext
            context = new DecorContext(applicationContext, getContext().getResources());
            if (mTheme != -1) {
                context.setTheme(mTheme);
            }
        }
    } else {
        //使用应用程序上下文
        context = getContext();
    }
    //直接创建DecorView
    return new DecorView(context, featureId, this, getAttributes());
}
```
这时只是创建了 PhoneWindow，和DecorView，但目前二者也没有任何关系，产生关系是在ActivityThread.performResumeActivity 中，再调用 r.activity.performResume()，调用 r.activity.makeVisible，将 DecorView 添加到当前的 Window 上。


### 1.3  Window 创建过程

activity.attach()方法里面：
```Java
final void attach(Context context, ActivityThread aThread, Instrumentation instr, IBinder token, int ident, Application application, Intent intent, ActivityInfo info, CharSequence title, Activity parent, String id, NonConfigurationInstances lastNonConfigurationInstances, Configuration config, String referrer, IVoiceInteractor voiceInteractor) {
    attachBaseContext(context);

    mWindow = new PhoneWindow(this); //创建 PhoneWindow
    mWindow.setCallback(this);
    mWindow.setOnWindowDismissedCallback(this);
    mWindow.getLayoutInflater().setPrivateFactory(this);
    ...
    mApplication = application; //所属的 Application
    ...
    //设置并获取 WindowManagerImpl 对象
    mWindow.setWindowManager(
            (WindowManager)context.getSystemService(Context.WINDOW_SERVICE),
            mToken, mComponent.flattenToString(),
            (info.flags & ActivityInfo.FLAG_HARDWARE_ACCELERATED) != 0);
    if (mParent != null) {
        mWindow.setContainer(mParent.getWindow());
    }
    mWindowManager = mWindow.getWindowManager();
    mCurrentConfig = config;
}
```

可看出 Activity 里新建一个 PhoneWindow 对象。在 Android 中，Window 是个抽象的概念， Android 中 Window 的具体实现类是 PhoneWindow，Activity 和 Dialog 中的 Window 对象都是 PhoneWindow。

同时得到一个 WindowManager 对象，WindowManager 是一个抽象类，这个 WindowManager 的具体实现是在 WindowManagerImpl 中，对比 Context 和 ContextImpl。

Window.setWindowManager()：
```Java
public void setWindowManager(WindowManager wm, IBinder appToken, String appName, boolean hardwareAccelerated) { 
    ...    
    mWindowManager = ((WindowManagerImpl)wm).createLocalWindowManager(this);
    ...
}
```

每个 Activity 会有一个 WindowManager 对象，这个 mWindowManager 就是和 WindowManagerService 进行通信，也是 WindowManagerService 识别 View 具体属于那个 Activity 的关键，创建时传入 IBinder 类型的 mToken。

```Java
mWindow.setWindowManager(..., mToken, ..., ...)
```

这个 Activity 的 mToken，这个 mToken 是一个 IBinder，WindowManagerService 就是通过这个 IBinder 来管理 Activity 里的 View。

**Activity 与 PhoneWindow 与 DecorView 关系图：**

<img src="https://raw.githubusercontent.com/jeanboydev/Android-ReadTheFuckingSourceCode/master/resources/images/android/android_activity_window_view/android_phonewindow_decorview.png" alt=""/>

**Activity Resume方法**

ActivityThread.handleResumeActivity()：
```Java
final void handleResumeActivity(IBinder token, boolean clearHide, boolean isForward, boolean reallyResume) {
    //执行到 onResume()
    ActivityClientRecord r = performResumeActivity(token, clearHide);

    if (r != null) {
        final Activity a = r.activity;
        boolean willBeVisible = !a.mStartedActivity;
        ...
        if (r.window == null && !a.mFinished && willBeVisible) {
            r.window = r.activity.getWindow();
            View decor = r.window.getDecorView();
            decor.setVisibility(View.INVISIBLE);
            ViewManager wm = a.getWindowManager();
            WindowManager.LayoutParams l = r.window.getAttributes();
            a.mDecor = decor;
            l.type = WindowManager.LayoutParams.TYPE_BASE_APPLICATION;
            l.softInputMode |= forwardBit;
            if (a.mVisibleFromClient) {
                a.mWindowAdded = true;
                wm.addView(decor, l);
            }

        }
        ...
        if (!r.activity.mFinished && willBeVisible
                && r.activity.mDecor != null && !r.hideForNow) {
            ...
            mNumVisibleActivities++;
            if (r.activity.mVisibleFromClient) {
                //添加视图，详见下面分析
                r.activity.makeVisible(); 
            }
        }

        //resume 完成
        if (reallyResume) {
              ActivityManagerNative.getDefault().activityResumed(token);
        }
    } else {
        ...
    }
}

public final ActivityClientRecord performResumeActivity(IBinder token, boolean clearHide) {
    ActivityClientRecord r = mActivities.get(token);
    if (r != null && !r.activity.mFinished) {
        ...
        //回调 onResume()
        r.activity.performResume();
        ...
    }
    return r;
}
```

```Java
void makeVisible() {
    if (!mWindowAdded) {
        ViewManager wm = getWindowManager();
        //详见下面分析
        wm.addView(mDecor, getWindow().getAttributes());
        mWindowAdded = true;
    }
    mDecor.setVisibility(View.VISIBLE);
}
```

WindowManager 的 addView 的具体实现在 WindowManagerImpl 中，而 WindowManagerImpl 的 addView 又会调用 WindowManagerGlobal.addView()。

```Java
public void addView(View view, ViewGroup.LayoutParams params,Display display, Window parentWindow) {
    ...
    ViewRootImpl root = new ViewRootImpl(view.getContext(), display);        
    view.setLayoutParams(wparams);    
    mViews.add(view);    
    mRoots.add(root);    
    mParams.add(wparams);        
    root.setView(view, wparams, panelParentView);
    ...
}
```

这个过程创建一个 ViewRootImpl，并将之前创建的 DecoView 作为参数传入，以后 DecoView 的事件都由 ViewRootImpl 来管理了，比如，DecoView 上添加 View，删除 View。ViewRootImpl 实现了 ViewParent 这个接口，这个接口最常见的一个方法是 requestLayout()。

ViewRootImpl 是个 ViewParent，在 DecoView 添加的 View 时，就会将 View 中的 ViewParent 设为 DecoView 所在的 ViewRootImpl，View 的 ViewParent 相同时，理解为这些 View 在一个 View 链上。所以每当调用 View 的 requestLayout()时，其实是调用到 ViewRootImpl，ViewRootImpl 会控制整个事件的流程。可以看出一个 ViewRootImpl 对添加到 DecoView 的所有 View 进行事件管理。

```Java
public ViewRootImpl(Context context, Display display) {
    mContext = context;
    //获取 IWindowSession 的代理类
    mWindowSession = WindowManagerGlobal.getWindowSession();
    mDisplay = display;
    mThread = Thread.currentThread(); //主线程
    mWindow = new W(this); 
    mChoreographer = Choreographer.getInstance();
    ...
}

public void setView(View view, WindowManager.LayoutParams attrs, View panelParentView) {
  synchronized (this) {
    ...
    // 重要：开始绘制，接受VSYN信号
    requestLayout();    
      
    if ((mWindowAttributes.inputFeatures
        & WindowManager.LayoutParams.INPUT_FEATURE_NO_INPUT_CHANNEL) == 0) {
        mInputChannel = new InputChannel(); //创建客户端的InputChannel对象
    }
    //通过 Binder 调用，进入 system 进程的 Session
    res = mWindowSession.addToDisplay(mWindow, mSeq, mWindowAttributes,
          getHostVisibility(), mDisplay.getDisplayId(),
          mAttachInfo.mContentInsets, mAttachInfo.mStableInsets,
          mAttachInfo.mOutsets, mInputChannel); // 这里将客户端的InputChannel对象作为参数传入
    ...  
    if (mInputChannel != null) {
          if (mInputQueueCallback != null) {
              mInputQueue = new InputQueue();
              mInputQueueCallback.onInputQueueCreated(mInputQueue);
          }
          //创建WindowInputEventReceiver对象
          mInputEventReceiver = new WindowInputEventReceiver(mInputChannel,
                  Looper.myLooper());
     }
    ...
  }
}
// View绘制的入口
public void requestLayout() {
    if (!mHandlingLayoutInLayoutRequest) {
        checkThread();
        mLayoutRequested = true;
        scheduleTraversals();
    }
}
```

WindowManagerGlobal：
```Java
public static IWindowSession getWindowSession() {
    synchronized (WindowManagerGlobal.class) {
        if (sWindowSession == null) {
            try {
                //获取 InputManagerService 的代理类
                InputMethodManager imm = InputMethodManager.getInstance();
                //获取 WindowManagerService 的代理类
                IWindowManager windowManager = getWindowManagerService();
                //经过 Binder 调用，最终调用 WindowManagerService
                sWindowSession = windowManager.openSession(
                        new IWindowSessionCallback.Stub() {...},
                        imm.getClient(), imm.getInputContext());
            } catch (RemoteException e) {
                ...
            }
        }
        return sWindowSession
    }
}
```

通过 binder 调用进入 system_server 进程。
```Java
final class Session extends IWindowSession.Stub implements IBinder.DeathRecipient {

    public int addToDisplay(IWindow window, int seq, WindowManager.LayoutParams attrs, int viewVisibility, int displayId, Rect outContentInsets, Rect outStableInsets, Rect outOutsets, InputChannel outInputChannel) {
        //详情见下面
        return mService.addWindow(this, window, seq, attrs, viewVisibility, displayId,
                outContentInsets, outStableInsets, outOutsets, outInputChannel);
    }
}
```

**Window的添加过程**

```Java
public int addWindow(Session session, IWindow client, int seq, WindowManager.LayoutParams attrs, int viewVisibility, int displayId, Rect outContentInsets, Rect outStableInsets, Rect outOutsets, InputChannel outInputChannel) {
    ...
    WindowToken token = mTokenMap.get(attrs.token);
    //创建 WindowState
    WindowState win = new WindowState(this, session, client, token,
                attachedWindow, appOp[0], seq, attrs, viewVisibility, displayContent);
    ...
        
    if (outInputChannel != null && (attrs.inputFeatures & WindowManager.LayoutParams.INPUT_FEATURE_NO_INPUT_CHANNEL) == 0) {
           String name = win.makeInputChannelName();
           // 创建socket pair用于通信
           InputChannel[] inputChannels = InputChannel.openInputChannelPair(name);
           // 将服务端的socket赋给服务端的WindowState
           win.setInputChannel(inputChannels[0]);
           // 将客户端的socket放入outInputChannel,最终返回客户端应用进程
           inputChannels[1].transferTo(outInputChannel);
           // 将服务端的socket(win.mInputChannel)注册到InputDispatcher中
           mInputManager.registerInputChannel(win.mInputChannel, win.mInputWindowHandle);
    }        
        
    //调整 WindowManager 的 LayoutParams 参数
    mPolicy.adjustWindowParamsLw(win.mAttrs);
    res = mPolicy.prepareAddWindowLw(win, attrs);
    addWindowToListInOrderLocked(win, true);
    // 设置 input
    mInputManager.registerInputChannel(win.mInputChannel, win.mInputWindowHandle);
    // 创建 Surface 与 SurfaceFlinger 通信，详见下面[SurfaceFlinger 图形系统]
    win.attach(); // -> Session.windowAddedLocked()
    mWindowMap.put(client.asBinder(), win);
    
    if (win.canReceiveKeys()) {
        //当该窗口能接收按键事件，则更新聚焦窗口
        focusChanged = updateFocusedWindowLocked(UPDATE_FOCUS_WILL_ASSIGN_LAYERS,
                false /*updateInputWindows*/);
    }
    assignLayersLocked(displayContent.getWindowList());
    ...
}
```

`WMS`会为这个添加的窗口分配`Surface`，并确定窗口的显示次序，负责显示界面的是画布`Surface`，而不是窗口本身，`WMS`会把`Surface`交给`SurfaceFlinger`处理，`SurfaceFlinger`会把这些`Surface`混合并绘制到屏幕上

<img src="https://raw.githubusercontent.com/jeanboydev/Android-ReadTheFuckingSourceCode/master/resources/images/android/android_activity_window_view/android_activity_window_create.png" alt=""/>

**Window的更新过程**
Window的更新过程和添加过程是类似的，需要调用WindowManager的updateViewLayout方法，然后会继续进入WindowManagerGlobal的updateViewLayout方法，我们直接从这个方法进行分析

```Java
public void updateViewLayout(View view, ViewGroup.LayoutParams params) {
    if (view == null) {
        throw new IllegalArgumentException("view must not be null");
    }
    if (!(params instanceof WindowManager.LayoutParams)) {
        throw new IllegalArgumentException("Params must be WindowManager.LayoutParams");
    }

    final WindowManager.LayoutParams wparams = (WindowManager.LayoutParams)params;
    //注释1
    view.setLayoutParams(wparams);
    synchronized (mLock) {
        //注释2
        int index = findViewLocked(view, true);
        //注释3
        ViewRootImpl root = mRoots.get(index);
        //注释4
        mParams.remove(index);
        //注释5
        mParams.add(index, wparams);
        //注释6
        root.setLayoutParams(wparams, false);
    }
}
```

注释6，调用`ViewRoot`的`setLayoutParams`方法，将更新的参数设置到`ViewRootImpl`中,setLayoutParams方法最终会调用`ViewRootImpl`的`scheduleTraversals`方法,我们看下这个方法

```Java
void scheduleTraversals() {
    if (!mTraversalScheduled) {
        mTraversalScheduled = true;
        mTraversalBarrier = mHandler.getLooper().getQueue().postSyncBarrier();
        //注释1
        mChoreographer.postCallback(
                Choreographer.CALLBACK_TRAVERSAL, mTraversalRunnable, null);
        if (!mUnbufferedInputDispatch) {
            scheduleConsumeBatchedInput();
        }
        notifyRendererOfFramePending();
        pokeDrawLockIfNeeded();
    }
}

final class TraversalRunnable implements Runnable {
	@Override
    public void run() {
        doTraversal();
    }
}

void doTraversal() {
    if (mTraversalScheduled) {
        mTraversalScheduled = false;
        mHandler.getLooper().getQueue().removeSyncBarrier(mTraversalBarrier);
        performTraversals();
    }
}
```

这个方法又调用了`performTraversals`,这个方法中更新了`Window`的视图，并且完成了View的绘制流程，`measure，layout，draw`,这样就完成了View的更新。

```Java
void windowAddedLocked(String packageName) {
    ...
    if (mSurfaceSession == null) { 
        ...
        mSurfaceSession = new SurfaceSession();
        ...
    }
}

//SurfaceSession类的构造方法
public final class SurfaceSession {
    private long mNativeClient; // SurfaceComposerClient

    public SurfaceSession() {
        mNativeClient = nativeCreate(); 
    }
}
```
这里调用了native方法nativeCreate()，这个方法其实是返回了一个SurfaceComposerClient指针。那这个对象是怎么创建的呢？

```C++
// [android_view_SurfaceSession.cpp]
static jlong nativeCreate(JNIEnv* env, jclass clazz) {
    SurfaceComposerClient* client = new SurfaceComposerClient(); //构造函数其实并没有做什么
    client->incStrong((void*)nativeCreate);
    return reinterpret_cast<jlong>(client);
}
```
即构造了一个SurfaceComposerClient对象。并返回它的指针。这个对象一个应用程序就有一个，它是应用程序与SurfaceFlinger沟通的桥梁，为什么这么说呢？在SurfaceComposerClient指针第一次使用时会调用下面这个方法:
```C++
//这个方法在第一次使用SurfaceComposerClient的指针的时候会调用
void SurfaceComposerClient::onFirstRef() {
    ....
    sp<ISurfaceComposerClient> conn;
    //sf 就是SurfaceFlinger
    conn = (rootProducer != nullptr) ? sf->createScopedConnection(rootProducer) :
            sf->createConnection();
    ...
}
```
即通过SurfaceFlinger(它本身具有跨进程通信的能力)创建了一个ISurfaceComposerClient对象:
```C++
sp<ISurfaceComposerClient> SurfaceFlinger::createConnection() {
    return initClient(new Client(this)); //initClient这个方法其实并没有做什么，
}
```
即构造了一个Client对象，Client实现了ISurfaceComposerClient接口。是一个可以跨进程通信的aidl对象。即SurfaceComposerClient可以通过它来和SurfaceFlinger通信。除此之外它还可以创建Surface，并且维护一个应用程序的所有Layer(下文会分析到它是什么)。它是一个十分重要的对象，我们先来看一下它的组成,它所涉及的其他东西在下文分析中都会讲到:
```C++
class Client : public BnSurfaceComposerClient
{
public:
    ...
    void attachLayer(const sp<IBinder>& handle, const sp<Layer>& layer);
    void detachLayer(const Layer* layer);
    ...
private:
    // ISurfaceComposerClient interface。   gbp很重要，它维护这一个应用程序的渲染 Buffer队列
    virtual status_t createSurface(...sp<IBinder>* handle, sp<IGraphicBufferProducer>* gbp);

    virtual status_t destroySurface(const sp<IBinder>& handle); 

    //跨进程通信方法
    virtual status_t onTransact(uint32_t code, const Parcel& data, Parcel* reply, uint32_t flags);
    ...

    // constant
    sp<SurfaceFlinger> mFlinger;

    // protected by mLock
    DefaultKeyedVector< wp<IBinder>, wp<Layer> > mLayers; // 一个应用程序的所有Layer
    ...
};
```
经过上面这一顿源码分析，我们大概知道了ViewRootImpl.setView()所引发的主要操作:
 - WindowManagerService创建了一个WindowState。用来表示客户端的一个Window
 - WindowManagerService创建了一个SurfaceSession,SurfaceSession会与SurfaceFlinger构建链接，创建了一个SurfaceComposerClient对象，一个应用程序只具有一个这个对象。
 - SurfaceComposerClient创建了一个Client, 这个对象十分重要，它维护这应用程序的渲染核心数据，并负责与SurfaceFlinger通信。

![](https://user-gold-cdn.xitu.io/2019/1/15/1684f46fa3007b7d?imageView2/0/w/1280/h/960/format/webp/ignore-error/1)

参考： Android - SurfaceFlinger 图形系统 ： https://blog.csdn.net/freekiteyu/article/details/79483406

参考： Android图形系统综述(干货篇)： https://juejin.cn/post/6898525503960186887


### 1.4 WMS简介

![](https://upload-images.jianshu.io/upload_images/2828107-9ddff2816fe1805e.png?imageMogr2/auto-orient/strip|imageView2/2/w/614/format/webp)

**一、 Activity 、Window、View**

Activity是系统可视化交互组件，四大组件都由AMS统一管理生命周期，事实上它的职责只是生命周期的管理，由设计模式的单一职责的原则，那势必需要将Activity和其上的视图View进行解耦，那么就引入Window的概念，它是个抽象类，对于Activity来说，它的具体实现类是PhoneWindow，在Activity执行attach的时候，会创建一个PhoneWindow对象。PhoneWindow作为装载根视图DecorView的顶级容器，Activity通过setContentView实际上是调用PhoneWindow来创建DecorView，并解析xml布局加载到DecorView的contentView部分。

![](https://upload-images.jianshu.io/upload_images/2828107-6dcd9a3be935afd2.png?imageMogr2/auto-orient/strip|imageView2/2/w/260/format/webp)

**二、Activity与Window关联分析**

Activity与Window联系是非常紧密，很多显示相关操作需要两者密切配合，那么如何保证他们的一致性呢？Android通过token来保证两者的一致性校验：

token流向简单归纳如下：

1）new ActivityRecord的时候会new一个token与之对应。

2）ApplicationThread scheduleLaunchActivity的时候，ActivityClientRecord 接收这个token。

3）activity.attach传入该token。

4）setWindowManager的时候传入该token,最终由Window的AppToken接收。

5）在WindowManagerGlobal的addView方法中，执行adjustLayoutParamsForSubWindow，将WindowManager.LayoutParams wp,wp.token赋值appToken,并在之后的流程中，WindowManager.LayoutParams wp作为参数传入WMS的addWindow方法对应attrs.token。

6）WMS中通过WindowToken与之对应。

那么其实，Activity的token，Window中的token，连传入addWindow的attrs.token，都是同一个token，都是ActivityRecord构造函数中创建的Token对象。这样做保证了一致性，主要体现在如下两点：

- 将AMS中创建的ActivityRecord和Window挂钩，当前的window明确知道自己是哪一个Activity创建的。
- Window和AMS有联系，同时又和WMS有关系，appToken则保证了这种同步机制。

#### 三、窗口属性与类型

> WindowManagerGlobal的addView函数有个重要参数：WindowManager.LayoutParams，它对应有两个重要的值：flag与type。

-flags:表示Window的属性:

| flags                 | 意义                                                         |
| --------------------- | ------------------------------------------------------------ |
| FLAG_NOT_FOCUSABLE    | 表示Window不需要获取焦点，也不需要接收各种输入事件，此标记会同时启用FLAG_NOT_TOUCH_MODAL，最终事件会直接传递给下层具有焦点的Window。 |
| FLAG_NOT_TOUCH_MODAL  | 系统会将当前Window区域以外的单击事件传递给底层的Window，当前Window区域以内的单击事件则自己处理，这个标记很重要，一般来说都需要开启此标记，否则其他Window将无法接收到单击事件。 |
| FLAG_SHOW_WHEN_LOCKED | 开启此模式可以让Window显示在锁屏的界面上。                   |

-type: 表示窗口的类型（具体值太多了就不一一列举了，具体可以去WindowManager的LayoutParams看详细类型描述），窗口类型大体上就分三类：

| window类型         | 特点                             | 层级范围  | 典型window代表                       |
| ------------------ | -------------------------------- | --------- | ------------------------------------ |
| system window      | 独立存在                         | 2000~2999 | Toast 、警告提示window、键盘window等 |
| application window | 属于应用的窗口                   | 1~99      | 对应的就是activity、dialog的window   |
| sub window         | 需要依附于父window，不能独立存在 | 1000~1999 | popupWindow                          |

#### 四、窗口组织方式（分组与分层）

Android采用的是层叠式的布局

![img](https://upload-images.jianshu.io/upload_images/2828107-cc8a94511927a87b.png?imageMogr2/auto-orient/strip|imageView2/2/w/453/format/webp)

这个部分逻辑主要在WMS.addWindow中，这个方法非常非常重要！

**分组**：
子窗口与其依附的父窗口属于同一组，共用相同的token。

**分层**：
WindowState在WMS中对应一个具体的窗口。它有两个重要属性：

- mBaseLayer:它按窗口类型来决定z-order顺序。
- mSubLayer：它按值的大小与正负关系来决定多个子窗口在父窗口中的前后关系，以及相互之间的顺序。

然后，按如下流程来调整窗口的层级关系:

#### 五、View、WindowState、Surface的关系

**1）添加Window（WMS与应用层通信）**
ViewRootImpl.setView()方法会向WMS请求添加一个Window,mWindowSession.addToDisplay()跨进程最终调用到了WMS.addWindow(): 这里会创建**WindowState，它是WMS中描述应用程序窗口的对象**。

**2）与SurfaceFlinger建立连接（WMS与SurfaceFlinger通信）**
WMS.addWindow()中WindowState通过attach方法建立建立一个SurfaceSession走windowAddedLocked（）流程与SurfaceFlinger进行连接：
ComPoserService作为client 与 SurfaceFlinger server进行binder IPC , 获取到SurfaceFlinger创建的Client对象，它相当于是SurfaceFlinger内部对应用程序客户端的封装对象，而Client与SurfaceComposerClient又互为binder ipc的两端，SurfaceComposerClient为client端，Client为server端。

**3）创建Surface（WMS分别与应用程序和SurfaceFlinger通信）**

Surface是真正UI视图的载体和处理者。
ViewRootImpl内会new一个Surface，ViewRootImpl 、WindowState与Surface是一一对应关系。
创建Surface主要走的是ViewRootImpl setView操作的requestLayout流程中的relayoutWindow部分：
这个过程实际上就是在SurfaceFlinger创建Layer，对应在客户端通过SurfaceControl在native层创建Surface并copyForm返回给ViewRootImpl内java层的Surface，为什么这么麻烦？因为Surface主要负责调用绘制引擎执行渲染视图的操作，这部分工作在native效果更高。并且Android4.0之后的硬件加速绘制，渲染过程是又native进程RenderThread来负责的。

三者关系是：

`View`是视图的素材；
`WindowState`是窗口实体对象，WMS会通过z-order计算来决定窗口的层级关系，为SurfaceFlinger合成Layer提供层级依据。
`Surface`是View的载体和处理者。它会调用绘制引擎处理View，然后申请一块buffer，存入绘制素材，传递给SurfaceFlinger。

**问题一：Surface跨进程传递 ?**

```java
public class Surface implements Parcelable {
    // Surface.writeToParcel的关键对象为mGraphicBufferProducer
    // Surface.readFromParcel的关键对象为mGraphicBufferProducer
}

sp<Surface> SurfaceControl::generateSurfaceLocked() const {
    mSurfaceData = new Surface(mGraphicBufferProducer, false);
    return mSurfaceData;
}
```

Surface跨进程传递的是mGraphicBufferProducer，不是Buffer

**问题二：Activity中的Surface是怎么跨进程传回应用本身? **

Activity本身创建的Surface为空对象，通过系统的SurfaceControl赋予了生机。



#### 六、视图绘制的整体流程

梳理ViewRootImpl#scheduleTraversals( )流程，主要参与的有如下几个模块：

**HwComposer**: 产生vsync信号
周期性唤醒DipsSyncThread产生虚拟化Vsync信号，EventThread负责请求和分发vsync信号分别到app与surfaceFlinger。

**UIThread**: 绘制
通过Choreographer请求vsync信号，接收信号执行doFrame，走绘制流程，初始化RenderThread并最终draw出DisplayList。

**RenderThread**: 渲染
同步DisplayList数据；dequeueBuffer；渲染数据并保存到buffer；queueBuffer同时更新Layer并触发invalidate-sf-vsync请求。

**SurfaceFlinger**: 合成送显
INVALIDATE:接收invalidate-sf-vsync请求，acquireBuffer更新脏区域、发送refresh-sf-vsync请求。
REFRESH:接收refresh-sf-vsync请求，按z-order计算可见区域，合成视图并做栅格化处理，通过FrameBuffer送显。

![](https://upload-images.jianshu.io/upload_images/2828107-8f8145c4b2353a01.jpeg?imageMogr2/auto-orient/strip|imageView2/2/w/1200/format/webp)

七、Input管理

Input系统中，WMS主要参与InputDispatcher寻找焦点窗口建立连接通信的过程。

1）通信：
应用层与WMS通信是进程间通信，需要binder call。
WMS与InputDispacher都属于system_server进程，属于进程内通信。

2）在Input事件触发之前的UI绘制阶段ViewRootImpl已经通过setView（对应的WMSaddWindow）让WMS创建InputChannel， 会创建一对socket pair用于通信，分别注册到Server端（InputDispatcher）和client端（app）。两端都通过各自Looper监听了对端的写操作，一旦对端搞事情，马上回调响应。另外Server端会封装一个Connection，它描述的是一个连接通道，主要包含：服务端的inputChannel 、outboundQueue以及waitQueue。它属于一个连接之后数据操作的渠道。并且通过mConnectionsByFd以(fd，connection)键值对形式统一管理Connection。mConnectionsByFd它就像一个电话薄，每次InputDispacher要打电话，先去查对应的connection，如果对方准备好了，你们就开始喂喂喂地打电话。

WMS在Input系统中扮演的其实是个中转站的角色。

![](https://upload-images.jianshu.io/upload_images/2828107-9ca4619bd57f58ca.png?imageMogr2/auto-orient/strip|imageView2/2/w/1200/format/webp)

### 1.5 PMS 原理

PackageManagerService（简称 PMS），是 Android 系统核心服务之一，处理包管理相关的工作，常见的比如安装、卸载应用等。

PackageManager是个抽象类，一般使用的是它的实现类：ApplicationPackageManager。PackageManager提供的功能主要包含如下几点：
- 提供一个应用程序的所有信息（ApplicationInfo）。

- 提供四大组件的信息。
- 查询permission相关信息。
- 提供包的信息。
- 安装、卸载APK。  

**1.5.1 installd**

installd 是由 Android 系统的 init 进程(pid=1)，在解析 init.rc 文件的如下代码块时，通过 fork 创建的用户空间的守护进程 installd。installd 是随着系统启动过程中 main class 而启动的，并且会创建一个 socket 套接字，用于跟上层的 PKMS 进行交互。

**1.5.1 PMS 初始化**

```
private void startBootstrapServices() {
    //启动installer服务
    Installer installer = mSystemServiceManager.startService(Installer.class);
    //创建 PKMS 对象【1】
    mPackageManagerService = PackageManagerService.main(mSystemContext, installer,
                      mFactoryTestMode != FactoryTest.FACTORY_TEST_OFF, mOnlyCore);
    //PMS是否首次启动
    mFirstBoot = mPackageManagerService.isFirstBoot();

    //【2】
    mPackageManager = mSystemContext.getPackageManager();
    //...
}
```

**Installer **服务负责Package安装卸载、更新、迁移。通过socket和installd简历通信。

```
public static PackageManagerService main(Context context, Installer installer, 
	boolean factoryTest, boolean onlyCore) {
    //初始化 PKMS 对象
    PackageManagerService m = new PackageManagerService(context, installer,
            factoryTest, onlyCore);
    //将 package 服务注册到 ServiceManager，这是 binder 服务的常规注册流程
    ServiceManager.addService("package", m);
    return m;
}
```

该方法的主要功能创建 PKMS 对象，并将其注册到 `ServiceManager` 中，内部是一个 HashMap 的集合，存储了很多相关的 `binder` 服务，缓存起来，我们在使用的时候， 会通过 `getService(key)` 的方式去 `map`中获取，ServiceManger 工作流程详见：[Android - Binder 机制](https://github.com/jeanboydev/Android-ReadTheFuckingSourceCode/blob/master/android/Android-Binder%E8%BF%9B%E7%A8%8B%E9%97%B4%E9%80%9A%E8%AE%AF.md)。

[1] PMS_START阶段
- 构造Settings类：这个是Android的全局管理者，用于协助PMS保存所有的安装包信息;
- 保存Installer对象；
- 初始化SystemConfig，获取系统配置信息，包括全局属性、groupid以及系统权限。初始化一些功能类，包括：PackageDexOptimizer （dex优化工具类） 、 DexManager（dex管理类）、PackageHandler（建立package相关操作的消息循环）等；
- 创建data下的各种目录，比如data/app, data/app-private等。

[2] PMS_SYSTEM_SCAN_START阶段

 - 通过scanDirTracedLI扫描系统目录文件，包括：/system/framework 、/system/priv-app 、/system/app 这俩都是放系统app、/vendor/overlay、/vendor/app、oem/app。

[3] PMS_DATA_SCAN_START阶段
 - 通过scanDirTracedLI扫描/data/app和/data/app-private目录下的文件。

[4] PMS_SCAN_END阶段
 - 将上述信息写回/data/system/packages.xml。

[5] PMS_READY阶段

 - 创建服务PackageInstallerService。

<img src="https://raw.githubusercontent.com/jeanboydev/Android-ReadTheFuckingSourceCode/master/resources/images/android/android_pkms/07.png" alt=""/>

附APK安装流程：

- 点击 APK 安装，会启动 PackageInstallerActivity，再进入 InstallInstalling 这两个 Activity 显示应用信息

- 点击页面上的安装，将 APK 信息存入 PackageInstaller.Session 传到 PMS（具体将APK的信息通过IO流的形式写入到PackageInstaller.Session中。调用PackageInstaller.Session的commit方法，将APK的信息交由PMS处理。）

- PMS会做两件事，拷贝安装包和装载代码

- 在拷贝安装包过程中会开启 Service 来 copyAPK 、检查apk安装路径，包的状态

- 拷贝完成以 base.apk 形式存在/data/app包名下

- 装载代码过程中，会继续解析 APK，把清单文件内容存放于 PMS

- 对 apk 进行签名校验

- 安装成功后，更新应用设置权限，发送广播通知桌面显示APP图标，安装失败则删除安装包和各种缓存文件

- 执行 dex2oat 优化（Android 虚拟机可以识别的是dex文件，应用使用过程中如果每次将dex文件加载进行内存，解释性执行字节码，效率会很低， 严重影响用户体验。通过dex2oat 优化后， 可以在系统运行之前利用合适的时机将dex文件字节码提前转化为虚拟机可以执行运行的机器码，后续直接从效率更高的机器码中运行，则运行阶段更加流畅，优化用户体验。）

  ![](https://www.pianshen.com/images/996/ba5f7072e9c5507f6fa023c678f4700c.png)

参考： https://www.jianshu.com/p/cb0555d62b9c

### 1.6 输入子系统

##### Android输入系统介绍：

- **InputReader**: 负责从硬件获取输入，转换成事件（Event), 并传给Input Dispatcher.（InputReader获取事件过程，最终InputReader将input event放到InputDispatcher的mInboundQueue后唤醒InputDispacher）
- **InputDispatcher**: 将InputReader传送过来的Events分发给合适的窗口，并监控ANR。（将InputDispatcher中mInboundQueue中的eventEntry事件取出后, 找到目标window后,将eventEntry封装dispatchEntry加入到connection的outbound队列，通过InputPublisher将DispatchEntry发送给窗口。publishKeyEvent调用InputChanel的SendMessage()，SendMessage()再动用socket的send()函数，将打包好的Message发送给窗口。）
- **InputManagerService**： 负责InputReader 和 InputDispatcher的创建，并提供Policy 用于Events的预处理。
- **WindowManagerService**：管理InputManager 与 View（Window) 以及 ActivityManager 之间的通信。
- **View and Activity**：接收按键并处理。
- **ActivityManagerService**：ANR 处理。

**牵涉到的进程**：system_server 与 应用进程。
**进程对应的主要工作线程**：其中system_server中包含InputReaderThread和InputDispatcherThread。应用进程相关的主要是 UIThread。

![](https://upload-images.jianshu.io/upload_images/2828107-dc2e6339a9925a61.png?imageMogr2/auto-orient/strip|imageView2/2/w/710/format/webp)



**InputChannel通信**

InputDispatcher(system_server进程)通过publishKeyEvent把input事件发送给客户端

源头得追溯到应用的setView开始：

```Java
frameworks/base/core/java/android/view/ViewRootImpl.java

public void setView(View view, WindowManager.LayoutParams attrs, View panelParentView) {
    synchronized (this) {
      ...
      if ((mWindowAttributes.inputFeatures
          & WindowManager.LayoutParams.INPUT_FEATURE_NO_INPUT_CHANNEL) == 0) {
          mInputChannel = new InputChannel(); //创建客户端的InputChannel对象
      }
      //通过Binder调用，进入system进程的Session
      res = mWindowSession.addToDisplay(mWindow, mSeq, mWindowAttributes,
                  getHostVisibility(), mDisplay.getDisplayId(),
                  mAttachInfo.mContentInsets, mAttachInfo.mStableInsets,
                  mAttachInfo.mOutsets, mInputChannel);//这里将客户端的InputChannel对象作为参数传入
      ...
      if (mInputChannel != null) {
          if (mInputQueueCallback != null) {
              mInputQueue = new InputQueue();
              mInputQueueCallback.onInputQueueCreated(mInputQueue);
          }
          //创建WindowInputEventReceiver对象
          mInputEventReceiver = new WindowInputEventReceiver(mInputChannel,
                  Looper.myLooper());
      }
       // 处理WindowManagerService的返回结果，这里你会看到一些非常熟悉的异常
       // 一大堆儿关于Window操作异常
       if (res < WindowManagerGlobal.ADD_OKAY) {
                mAttachInfo.mRootView = null;
                mAdded = false;
                mFallbackEventHandler.setView(null);
                unscheduleTraversals();
                setAccessibilityFocus(null, null);
                switch (res) {
                    case WindowManagerGlobal.ADD_BAD_APP_TOKEN:
                    case WindowManagerGlobal.ADD_BAD_SUBWINDOW_TOKEN:
                        throw new WindowManager.BadTokenException(
                                "Unable to add window -- token " + attrs.token
                                + " is not valid; is your activity running?");
                    case WindowManagerGlobal.ADD_NOT_APP_TOKEN:
                        throw new WindowManager.BadTokenException(
                                "Unable to add window -- token " + attrs.token
                                + " is not for an application");
                    case WindowManagerGlobal.ADD_APP_EXITING:
                        throw new WindowManager.BadTokenException(
                                "Unable to add window -- app for token " + attrs.token
                                + " is exiting");
                    case WindowManagerGlobal.ADD_DUPLICATE_ADD:
                        throw new WindowManager.BadTokenException(
                                "Unable to add window -- window " + mWindow
                                + " has already been added");
                    case WindowManagerGlobal.ADD_STARTING_NOT_NEEDED:
                        // Silently ignore -- we would have just removed it
                        // right away, anyway.
                        return;
                    case WindowManagerGlobal.ADD_MULTIPLE_SINGLETON:
                        throw new WindowManager.BadTokenException("Unable to add window "
                                + mWindow + " -- another window of type "
                                + mWindowAttributes.type + " already exists");
                    case WindowManagerGlobal.ADD_PERMISSION_DENIED:
                        throw new WindowManager.BadTokenException("Unable to add window "
                                + mWindow + " -- permission denied for window type "
                                + mWindowAttributes.type);
                    case WindowManagerGlobal.ADD_INVALID_DISPLAY:
                        throw new WindowManager.InvalidDisplayException("Unable to add window "
                                + mWindow + " -- the specified display can not be found");
                    case WindowManagerGlobal.ADD_INVALID_TYPE:
                        throw new WindowManager.InvalidDisplayException("Unable to add window "
                                + mWindow + " -- the specified window type "
                                + mWindowAttributes.type + " is not valid");
                }
                throw new RuntimeException(
                        "Unable to add window -- unknown error code " + res);
            }      
        // 将ViewRootImpl添加到DecorView
        // 这也是后续调用View.requestLayout，最终会调用到ViewRootImpl的requestLayout
        // 调用View的requestLayout会不断的调用parent.requestLayout,实际最终走到ViewRootImpl的requestLayout
        view.assignParent(this);        
    }
}
```
添加窗口流程，它包含了App与SurfaceFlinger服务建立连接的部分，也是包含了今天要介绍的InputChannel建立连接的部分

最终调用的是WMS的addWindow方法
```Java
frameworks/base/services/core/java/com/android/server/wm/WindowManagerService.java

public int addWindow(Session session, IWindow client, int seq,
    WindowManager.LayoutParams attrs, int viewVisibility, int displayId,
    Rect outContentInsets, Rect outStableInsets, Rect outOutsets,
        InputChannel outInputChannel) {
        //WindowState是窗口对象
        WindowState win = new WindowState(this, session, client, token, attachedWindow, appOp[0], seq, attrs, viewVisibility, displayContent);
        if (outInputChannel != null && (attrs.inputFeatures & WindowManager.LayoutParams.INPUT_FEATURE_NO_INPUT_CHANNEL) == 0) {
            String name = win.makeInputChannelName();
            // 创建socket pair用于通信
            InputChannel[] inputChannels = InputChannel.openInputChannelPair(name);
            // 将服务端的socket赋给服务端的WindowState
            win.setInputChannel(inputChannels[0]);
            // 将客户端的socket放入outInputChannel,最终返回客户端应用进程
            inputChannels[1].transferTo(outInputChannel);
            // 将服务端的socket(win.mInputChannel)注册到InputDispatcher中
            mInputManager.registerInputChannel(win.mInputChannel, win.mInputWindowHandle);
        }
}       
```
InputChannel通过InputChannel.openInputChannelPair分别窗建一对InputChannel，然后将Server端的InputChannel注册到InputDispatcher中，将Client端的InputChannel返回给客户端应用。

1）Server端的InputChannel注册到InputDispatcher中：
```C++
status_t NativeInputManager::registerInputChannel(JNIEnv* /* env */, const sp<InputChannel>& inputChannel, const sp<InputWindowHandle>& inputWindowHandle, bool monitor) {
   return mInputManager->getDispatcher()->registerInputChannel(inputChannel, inputWindowHandle, monitor);
}
```
通过InputDispatcher的registerInputChannel注册

```C++
frameworks/native/services/inputflinger/InputDispatcher.cpp

status_t InputDispatcher::registerInputChannel(const sp<InputChannel>& inputChannel, const sp<InputWindowHandle>& inputWindowHandle, bool monitor) {
   sp<Connection> connection = new Connection(inputChannel, inputWindowHandle, monitor);
   int fd = inputChannel->getFd();
   mConnectionsByFd.add(fd, connection);
   mLooper->addFd(fd, 0, ALOOPER_EVENT_INPUT, handleReceiveCallback, this);
   mLooper->wake();
   return OK;
}

frameworks/native/services/inputflinger/InputDispatcher.h
class Connection : public RefBase {
   sp<InputChannel> inputChannel; // never null
   Queue<DispatchEntry> outboundQueue;
   Queue<DispatchEntry> waitQueue;
   explicit Connection(const sp<InputChannel>& inputChannel,
        const sp<InputWindowHandle>& inputWindowHandle, bool monitor);
};
```
这里，一个Connection 对象被创建出来，这个Connection表示客户端和服务端的一个输入数据通道，每个Connection都对应一个服务端的InputChannel，每个服务端的InputChannel又对应一个socket pair的fd。InputDispatcher用fd为索引，将所有的Connection保存在mConnectionByFd中。再将这个fd注册在InputDispatcher的Looper的监控列表里，这样一旦对端的socket写入数据，Looper就会被唤醒，接着就会调用回调函数handleReceiveCallback。另外，一个Dispatcher可能有多个Connection（多个Window）同时存在。

2）client端获取客户端的socket fd

```Java
inputChannels[1].transferTo(outInputChannel);
```
这个outInputChannel是客户端setView创建的，当参数传递过来的。
这里很明显就是将client端的fd传给outInputChannel，而AMS与应用通信是通过binder，因此此处fd是通过binder传递到应用。

然后在setView中会创建WindowInputEventReceiver对象，构造方法会调用super，在其父类InputEventReceiver的构造方法中会执行nativeInit，最终执行如下代码：

```C++
frameworks/base/core/jni/android_view_InputEventReceiver.cpp

status_t NativeInputEventReceiver::initialize() {
    setFdEvents(ALOOPER_EVENT_INPUT);  
    return OK;
}
void NativeInputEventReceiver::setFdEvents(int events) {
  if (mFdEvents != events) {
      mFdEvents = events;
      int fd = mInputConsumer.getChannel()->getFd();
      if (events) {
          //将socket客户端的fd添加到主线程的消息池
          mMessageQueue->getLooper()->addFd(fd, 0, events, this, NULL);
      } else {
          mMessageQueue->getLooper()->removeFd(fd);
      }
  }
}
```
此处的Looper便是应用主线程的Looper，将socket客户端的fd添加到应用线程的Looper来监听，回调方法为NativeInputEventReceiver。

整个通信流程总结：

**1)那么InputDispatcher通过focusWindow的fd获取到对应的connection，将DipatcherEntry放入outboundQueue中，InputDispatcher线程调用InputPublisher的publishKeyEvent向应用主线程发送input事件，然后对应事件从outboundQueue移到waitQueue，这个过程是异步的不用等待。**

**2)应用主线程收到消息后回调NativeInputEventReceiver.handleEvent()接收到该事件,调用InputConsumer的consumeEvents来处理该事件, 一路执行到ViewRootImpl.deliverInputEvent()方法。**

**3)应用程序事件分发完成后,则会执行finishInputEvent()方法.再进一步调用InputConsumer::sendFinishedSignal 告知InputDispatcher线程该时事件已处理完成。**

**4)InputDispatcher线程收到该事件后, 执行InputDispatcher::handleReceiveCallback();最终会调用doDispatchCycleFinishedLockedInterruptible()方法 ,将dispatchEntry事件从等待队列(waitQueue)中移除.**

InputDispatcher分发事件流程：

**1）InputReader唤醒InputDispacher执行分发处理。**

InputReader主要是将EventHub中的input_event转换成具体的EventEntry,并添加到InputDispatcher的mInboundQueue里,然后唤醒InputDispacher线程。InputDispacher线程有自己的Looper，被唤醒后会执行dispatchOnce方法，InputDispatcher处理的事件主要分两种：一种是command命令（Command是mPolicy处理的具体事务，这个mPolicy就是NativeInputManager，最终对应的上层是InputManagerService），一种是input event。每次dispatchOnce，会优先执行前者。

**2）InboundQueue队头取出事件，匹配焦点窗口，传递eventEntry。**

从mInboundQueue队列头部取出一个事件，寻找与之匹配的焦点窗口的inputTargets，这里先通过InputWindowHandle找到InputWindowInfo，再找到InputChannel，最终找到Connection，每个焦点窗口在InputDispacher里都有一个对应的Connection，通过这个Connection可以跟InputDispacher通信。然后会将eventEntry转为DispatchEntry放入Connection的outboundQueue。通过InputPublisher通过 InputChannel::sendMessage将DispatchEntry发送给窗口，再将dispatchEntry从outboundQueue移到waitQueue里。该通信过程是异步的，也就是说当InputDispatcher将Input事件发送给目标窗口后会立即返回，并不会等待窗口的处理结果。

**3）客户端的主线程的Looper会监控socket pair的客户端fd，一旦服务端（InputDispatcher）发送Input Event到socket pair的服务端 ，则客户端的Looper就会被唤醒，并调用NaitveInputEventReceiver的handleEvent()函数。**

**4）窗口处理完又将处理结果返回给InputDispatcher**

当窗口处理完事件后，会通过handleReceiveCallback()回调函数通知InputDispatcher。回调主要是post一个command,从waitQueue中将当前DispatchEntry移除，如果当前connection的outBoundQueque里还有DispatchEntry，则继续下一轮的Dispatch周期。

参考： https://www.jianshu.com/p/b09afd403f71

### 1.7 事件分发原理

![](https://mmbiz.qpic.cn/mmbiz_png/MOu2ZNAwZwOz8LBgD7PR3oSLmiapFPfegwSlgaDw7laO8uUAepia5JcO9IHDjeIwzUu2JghvckuIVo4hyeQuVy2Q/640?wx_fmt=png&tp=webp&wxfrom=5&wx_lazy=1&wx_co=1)

参考： https://mp.weixin.qq.com/s/nxiPBMyRzhkU_dwTqnp_rA

![](https://upload-images.jianshu.io/upload_images/966283-b9cb65aceea9219b.png?imageMogr2/auto-orient/strip|imageView2/2/w/885/format/webp)

应用层事件分发： Android事件分发机制详解：史上最全面、最易懂（https://blog.csdn.net/qq_32671919/article/details/77160482）

Android的事件分发机制是责任链模式，如果自己能处理则拦截事件并处理，如果自己处理不了或不确定能否处理则传给下一个对象。当事件从屏幕上产生后，其分发大致经历了几个过程：`屏幕->IMS->WMS->Activity->PhoneWindow->DecorView->ViewGroup->View`，当这个事件没有对象去处理时，它会往回传递，如果还没有被处理，则丢弃该事件。整个分发过程涉及到了三个重要的方法：

1. dispatchTouchEvent(): View 和 ViewGroup 都有，将触摸事件传递给目标 View，如果自己是目标 View，则将该事件分发给自己。
2. onInterceptTouchEvent(): 只存在于ViewGroup中，主要用于在ViewGroup拦截事件。
3. onTouchEvent(): 处理事件的具体函数。

分发流程：

- Activity.dispatchTouchEvent-->return if (PhoneWindow.superDispatchTouchEvent()) true else onTouchEvent(ev)
- PhoneWindow.superDispatchTouchEvent()-->DecorView.superDispatchTouchEvent-->ViewGroup.dispatchTouchEvent(), ViewGroup.dispatchTouchEvent 主要做了这些事情：
  1. 判断当前 View 所在 Window 是否被其它Window遮挡，如果被遮挡那么当前ViewGroup不处理该事件；
  2. 如果是ACTION_DOWN事件，首先会清除之前的所有状态；
  3. 判断当前ViewGroup是否拦截当前事件(FLAG_DISALLOW_INTERCEPT, onInterceptTouchEvent方法等)；
  4. 如果不拦截当前事件并且当前事件也不取消，则从后向前遍历ViewGroup中所有的子View，并查找到第一个满足条件的子View处理该事件；
  5. 如果存在子View处理该事件则结束查找；如果没有子View处理当前事件，那么当前ViewGroup则会处理该事件；
  6. 将ACTION_DOWN后续的事件都分发给同一个子View进行处理。如果当前ViewGroup拦截了后续的ACTION_MOVE、ACTION_UP事件，那么该事件会被取消。

不论是ViewGroup处理事件还是子View处理事件，最终都会调用到View中的dispatchTouchEvent方法中，即事件的最终处理都是在View中进行。用户设置的listener中的onTouchEvent方法、View中的onTouchEvent方法以及设置的click事件优先级是从高到低的。如果用户设置的onTouch监听返回true，则后续的两个方法就不会执行了。

**子 View 可以通过调用 ViewParent.requestDisallowInterceptTouchEvent() 方法来控制 ViewParent 对 onInterceptTouchEvent() 的调用，如果后续某个事件被拦截，子View会接收到ACTION_CANCEL事件，该事件后续事件将由拦截该事件的ViewGroup来消费。如果未拦截，则按照正常分发流程处理**。

**滑动冲突**

外部拦截法：即父View根据需要对事件进行拦截。逻辑处理放在父View的onInterceptTouchEvent方法中。我们只需要重写父View的onInterceptTouchEvent方法，并根据逻辑需要在ACTION_MOVE中做相应的拦截即可。ACTION_DOWN 需要返回false，否则根据View事件分发机制，后续 ACTION_MOVE 与 ACTION_UP 事件都将默认交给父View去处理。

```Java
public boolean onInterceptTouchEvent(MotionEvent event) {
    boolean intercepted = false;
    switch (event.getAction()) {
        case MotionEvent.ACTION_DOWN: {
            intercepted = false;
            break;
        }
        case MotionEvent.ACTION_MOVE: {
            if (/*满足父View的拦截要求*/) {
                intercepted = true;
            } else {
                intercepted = false;
            }
            break;
        }
        case MotionEvent.ACTION_UP: {
            intercepted = false;
            break;
        }
        default:
            break;
    }
    return intercepted;
}
```

内部拦截法：即父View不拦截任何事件，所有事件都传递给子View，子View根据需要决定是自己消费事件还是给父View处理。这需要子View使用parent.requestDisallowInterceptTouchEvent方法才能正常工作。

```Java
public boolean dispatchTouchEvent(MotionEvent event) {
    switch (event.getAction()) {
        case MotionEvent.ACTION_DOWN: {
            parent.requestDisallowInterceptTouchEvent(true);
            break;
        }
        case MotionEvent.ACTION_MOVE: {
            if (/*父View需要此类点击事件*/) {
                parent.requestDisallowInterceptTouchEvent(false);
            }
            break;
        }
        case MotionEvent.ACTION_UP: {
            break;
        }
        default:
            break;
    }
    return super.dispatchTouchEvent(event);
}

// 父View需要重写onInterceptTouchEvent方法：
public boolean onInterceptTouchEvent(MotionEvent event) {
    int action = event.getAction();
    if (action == MotionEvent.ACTION_DOWN) {
        return false;
    } else {
       return true;
    }
}
```

### 1.8 绘制原理

#### 1.8.1 Choreographer 

Choreographer 是 Android 4.1 新增的机制，用于配合系统的 VSYNC 中断信号。可以接收系统的 VSYNC 信号，统一管理应用的输入、动画和绘制等任务的执行时机。业界一般通过它来监控应用的帧率。

```java
public final class Choreographer {
    private final Looper mLooper;
    private final FrameHandler mHandler;
    private final FrameDisplayEventReceiver mDisplayEventReceiver;
    private CallbackRecord mCallbackPool;
    private final CallbackQueue[] mCallbackQueues;
    
    public static Choreographer getInstance() {
        return sThreadInstance.get();
    }    
    
    private static final ThreadLocal<Choreographer> sThreadInstance =
        new ThreadLocal<Choreographer>() {
        @Override
        protected Choreographer initialValue() {
            Looper looper = Looper.myLooper();
            if (looper == null) {
                throw new IllegalStateException("The current thread must have a looper!");
            }
            Choreographer choreographer = new Choreographer(looper, VSYNC_SOURCE_APP);
            if (looper == Looper.getMainLooper()) {
                mMainInstance = choreographer;
            }
            return choreographer;
        }
    };    
    
    private Choreographer(Looper looper, int vsyncSource) {
        mLooper = looper;
        mHandler = new FrameHandler(looper);
        // 是否开启VSYNC，开启VSYNC后将通过FrameDisplayEventReceiver接收VSYNC脉冲信号
        mDisplayEventReceiver = USE_VSYNC
                ? new FrameDisplayEventReceiver(looper, vsyncSource)
                : null;
        // Android手机屏幕采用60Hz的刷新频率
        mLastFrameTimeNanos = Long.MIN_VALUE;
        mFrameIntervalNanos = (long)(1000000000 / getRefreshRate());
        // 创建一个CallbackQueu的数组，默认为4
        // CallbackQueue中存放要执行的输入、动画、遍历绘制等任务
        // 也就是 CALLBACK_INPUT、CALLBACK_ANIMATION、CALLBACK_TRAVERSAL
        mCallbackQueues = new CallbackQueue[CALLBACK_LAST + 1];
        for (int i = 0; i <= CALLBACK_LAST; i++) {
            mCallbackQueues[i] = new CallbackQueue();
        }
        // b/68769804: For low FPS experiments.
        setFPSDivisor(SystemProperties.getInt(ThreadedRenderer.DEBUG_FPS_DIVISOR, 1));
    }    
    
    private final class FrameHandler extends Handler {
        public FrameHandler(Looper looper) {
            super(looper);
        }
        @Override
        public void handleMessage(Message msg) {
            switch (msg.what) {
                case MSG_DO_FRAME:
                    // 执行doFrame
                    // 如果启用VSYNC机制，当VSYNC信号到来时触发
                    doFrame(System.nanoTime(), 0);
                    break;
                case MSG_DO_SCHEDULE_VSYNC:
                    // 申请VSYNC信号，例如当前需要绘制任务时
                    doScheduleVsync();
                    break;
                case MSG_DO_SCHEDULE_CALLBACK:
                    // 需要延迟的任务，最终还是执行上述两个事件
                    doScheduleCallback(msg.arg1);
                    break;
            }
        }
    }    
}
```

CallbackQueue 是一个容量为 4 的数组，分别对应不同的任务类型。

```java
    private static final class CallbackRecord {
        public CallbackRecord next;
        public long dueTime;
        public Object action; // Runnable or FrameCallback
        public Object token;

        public void run(long frameTimeNanos) {
            if (token == FRAME_CALLBACK_TOKEN) {
                ((FrameCallback)action).doFrame(frameTimeNanos);
            } else {
                ((Runnable)action).run();
            }
        }
    }    
    
    private final class CallbackQueue {
        private CallbackRecord mHead;
    	...
    }   
```

![](https://upload-images.jianshu.io/upload_images/2573196-824cbc10acc6e291.png?imageMogr2/auto-orient/strip|imageView2/2/w/968/format/webp)

****



以 View 的绘制流程为例，从 ViewRootImpl 的 scheduleTraversals 方法开始，其内部通过 Choreographer 的 postCallback 将绘制任务添加到 Chorographer。

```java
public void requestLayout() {
    if (!mHandlingLayoutInLayoutRequest) {
        checkThread();
        mLayoutRequested = true;
        scheduleTraversals();
    }
}    

void scheduleTraversals() {
    if (!mTraversalScheduled) {
        mTraversalScheduled = true;
        // 同步屏障，阻塞所有的同步消息
        mTraversalBarrier = mHandler.getLooper().getQueue().postSyncBarrier();
        // 注意mTraversaRunnable是一个Runnable对象
        // 通过 Choreographer 发送绘制任务
        mChoreographer.postCallback(Choreographer.CALLBACK_TRAVERSAL, mTraversalRunnable, null);
     }
}
```

Choreographer 提供了两种添加任务的方式，postCallback() 和 postFrameCallback()，当然还有对应的 delay 方法。

- postCallback 对应调用 postCallbackDelayed

```csharp
public void postCallbackDelayed(int callbackType,
            Runnable action, Object token, long delayMillis) {
        // 最终都会调用到postCallbackDelayedInternal
        postCallbackDelayedInternal(callbackType, action, token, delayMillis);
}
```

- postFrameCallback 对应调用 postFrameCallbackDelayed

```csharp
public void postFrameCallbackDelayed(FrameCallback callback, long delayMillis) {
        //最终调用postCallbackDelayedInternal
        postCallbackDelayedInternal(CALLBACK_ANIMATION,
                callback, FRAME_CALLBACK_TOKEN, delayMillis);
 }
```

> postCallback 相比 postFrameCallback 更加灵活一些。

它们最终都会调用到 postCallbackDelayedInternal 方法：

```java
private void postCallbackDelayedInternal(int callbackType,
            Object action, Object token, long delayMillis) {

        synchronized (mLock) {
            // 当前时间
            final long now = SystemClock.uptimeMillis();
            // 加上延迟时间
            final long dueTime = now + delayMillis;
            // 根据任务类型添加到mCallbackQueues中
            // VSYNC信号处理任务具有优先级
            mCallbackQueues[callbackType].addCallbackLocked(dueTime, action, token);

            if (dueTime <= now) {
                //表示立即执行，立即申请VSYNC信号
                scheduleFrameLocked(now);
            } else {
                // 在指定时间运行，最终仍然会调用scheduleFrameLocked
                Message msg = mHandler.obtainMessage(MSG_DO_SCHEDULE_CALLBACK, action);
                // 到时根据callbackType在mCallbackQueues中查找执行
                msg.arg1 = callbackType;
                // 消息设置为异步
                msg.setAsynchronous(true);
                mHandler.sendMessageAtTime(msg, dueTime);
            }
        }
}
```

根据任务类型 callbackType 添加到对应的 CallbackQueue 内，然后判断任务是否有延迟，无延迟则立即执行 scheduleFrameLocked 方法，否则发送定时消息到 FrameHandler，不过其最终还是调用到 scheduleFrameLocked 方法：

```java
private void scheduleFrameLocked(long now) {
        //mFrameScheduled默认为false
        if (!mFrameScheduled) {
            mFrameScheduled = true;
            // 判断是否开启VSYNC
            if (USE_VSYNC) {
                // 判断是否在原线程
                if (isRunningOnLooperThreadLocked()) {
                    //默认会走这里
                    scheduleVsyncLocked();
                } else {
                    // 否则不在原线程，发送消息到原线程
                    // 最后还是调用scheduleVsyncLocked方法
                    Message msg = mHandler.obtainMessage(MSG_DO_SCHEDULE_VSYNC);
                    msg.setAsynchronous(true);
                    mHandler.sendMessageAtFrontOfQueue(msg);
                }
            } else {
                // 如果未开启VSYNC则直接doFrame方法
                final long nextFrameTime = Math.max(
                        mLastFrameTimeNanos / TimeUtils.NANOS_PER_MS + sFrameDelay, now);
                Message msg = mHandler.obtainMessage(MSG_DO_FRAME);
                msg.setAsynchronous(true);
                mHandler.sendMessageAtTime(msg, nextFrameTime);
            }
        }
}

    private void scheduleVsyncLocked() {
        // 调用 FrameDisplayEventReceiver 的scheduleVsync
   		// 实际调用到其父类DisplayEventReceiver
        mDisplayEventReceiver.scheduleVsync();
    }    
    
    private final class FrameDisplayEventReceiver extends DisplayEventReceiver
            implements Runnable {
        private boolean mHavePendingVsync;
        private long mTimestampNanos;
        private int mFrame;

        public FrameDisplayEventReceiver(Looper looper, int vsyncSource) {
            super(looper, vsyncSource);
        }

        @Override
        public void onVsync(long timestampNanos, int builtInDisplayId, int frame) {
            // VSYNC 信号的接收方法 onVsync
            if (builtInDisplayId != SurfaceControl.BUILT_IN_DISPLAY_ID_MAIN) {
                // 忽略来自非主屏的VSYNC信号
                scheduleVsync();  
                // ---> DisplayEventReceiver.scheduleVsync()
                // ---> nativeScheduleVsync(mReceiverPtr);
                return;
            }
            long now = System.nanoTime();
            if (timestampNanos > now) {
                timestampNanos = now;
            }

            if (mHavePendingVsync) {
            } else {
                mHavePendingVsync = true;
            }

            mTimestampNanos = timestampNanos;
            mFrame = frame;
			// 发送消息执行doFrame
            // 注意this，表示当前Runnable
            Message msg = Message.obtain(mHandler, this);
            msg.setAsynchronous(true);
            mHandler.sendMessageAtTime(msg, timestampNanos / TimeUtils.NANOS_PER_MS);
        }

        @Override
        public void run() {
            // 其实，是在mHandler里面执行
            mHavePendingVsync = false;
            doFrame(mTimestampNanos, mFrame);
        }
    }       
    
    void doFrame(long frameTimeNanos, int frame) {
        try {
            doCallbacks(Choreographer.CALLBACK_INPUT, frameTimeNanos);
            doCallbacks(Choreographer.CALLBACK_ANIMATION, frameTimeNanos);
            doCallbacks(Choreographer.CALLBACK_TRAVERSAL, frameTimeNanos);
            doCallbacks(Choreographer.CALLBACK_COMMIT, frameTimeNanos);
        } finally {}
    }    
    
    void doCallbacks(int callbackType, long frameTimeNanos) {
        CallbackRecord callbacks;
        try {
            for (CallbackRecord c = callbacks; c != null; c = c.next) {
                c.run(frameTimeNanos);
            }
        } finally {
            synchronized (mLock) {
                mCallbacksRunning = false;
                do {
                    final CallbackRecord next = callbacks.next;
                    recycleCallbackLocked(callbacks);
                    callbacks = next;
                } while (callbacks != null);
            }
        }
    }    
```

注意 USE_VSYNC，如果系统未开启 VSYNC 机制，此时直接发送 MSG_DO_FRAME 消息到 FrameHandler。注意查看上面贴出的 FrameHandler 代码，此时直接执行 doFrame 方法。

不过 Android 4.1 之后系统默认开启 VSYNC，还记得在 Choreographer 的构造方法会创建一个 FrameDisplayEventReceiver，scheduleVsyncLocked 方法将会通过它申请 VSYNC 信号。

> 这里注意 isRunningOnLooperThreadLocked 方法，其内部根据 Looper 判断是否在原线程，否则发送消息到 FrameHandler。最终还是会调用 scheduleVsyncLocked 方法申请 VSYNC 信号。

Choreographer 支持四种类型任务：输入、动画、绘制和提交，并配合系统的 VSYNC 进行刷新、绘制等流程。确实做到了统一协调管理。

<img src="https://upload-images.jianshu.io/upload_images/2573196-160ff338635cd5d3.png?imageMogr2/auto-orient/strip|imageView2/2/w/1012/format/webp" style="zoom:50%;" />

参考：Android中的SurfaceFlinger和Choreographer： https://www.jianshu.com/p/c046fcd125d2



#### 1.8.2 LayoutInfalter  解析过程

 Activity 加载 UI - 类图关系和视图结构。

![img](https://upload-images.jianshu.io/upload_images/2573196-42138207cee9516e.png?imageMogr2/auto-orient/strip|imageView2/2/w/1200/format/webp)

Activity加载UI-类图关系和视图结构

- 每个 Activity 都有一个关联的 Window 对象（该对象实际类型为 PhoneWindow，PhoneWindow 为 Window 的唯一实现类）用来描述应用程序窗口。
- 每个窗口内部又包含了一个 DecorView 对象，DecorView 继承自 FrameLayout；DecorView 用来描述窗口的视图 — xml 布局（我们通过 setContentView 方法设置的 xml 布局最终被添加到该 DecorView 对应 xml 布局中 id 为 content 的 FrameLayout 中，下面分析到）。
- 另外 requestFeature 必须要在 setContentView 方法之前，因为要根据该 Feature 为 DecorView 添加一个对应的 xml 布局文件；该布局包含上下两部分，标题栏和内容区域（id 为 content 的 FrameLayout）。

**LayoutInfalter 创建**

```java
LayoutInflater inflate = LayoutInflater.from(Context context); 

LayoutInflater inflate = (LayoutInflater) context.getSystemService(Context.LAYOUT_INFLATER_SERVICE);

 public static LayoutInflater from(Context context) {
    LayoutInflater LayoutInflater =
            (LayoutInflater) context .getSystemService(Context. LAYOUT_INFLATER_SERVICE);
    if ( LayoutInflater == null) {
        throw new AssertionError( "LayoutInflater not found.");
    }
    return LayoutInflater;
}

//【ContextImpl.java】
public Object getSystemService(String name) {
	// 内部通过HashMap缓存
    return SystemServiceRegistry.getSystemService(this, name);
}
```



```java
public View inflate(@LayoutRes int resource, @Nullable ViewGroup root, boolean attachToRoot) {
    final Resources res = getContext().getResources();
    final XmlResourceParser parser = res.getLayout(resource);
    try {
        //重点看下inflate方法
        return inflate(parser, root, attachToRoot);
    } finally {
        parser.close();
    }
}

public View inflate(XmlPullParser parser, @Nullable ViewGroup root, boolean attachToRoot) {
    synchronized (mConstructorArgs) {
        Trace.traceBegin(Trace.TRACE_TAG_VIEW, "inflate");

        final Context inflaterContext = mContext;
        //获取在XML设置的属性
        final AttributeSet attrs = Xml.asAttributeSet(parser);
        Context lastContext = (Context) mConstructorArgs[0];
        mConstructorArgs[0] = inflaterContext;
        //注意root容器在这里，在我们当前分析中该root就是mContentParent
        View result = root;

        try {
            // 查找xml布局的根节点
            int type;
            while ((type = parser.next()) != XmlPullParser.START_TAG &&
                    type != XmlPullParser.END_DOCUMENT) {
                // Empty
            }

            //找到起始根节点
            if (type != XmlPullParser.START_TAG) {
                throw new InflateException(parser.getPositionDescription()
                        + ": No start tag found!");
            }
            //获取到节点名称
            final String name = parser.getName();

            //判断是否是merge标签
            if (TAG_MERGE.equals(name)) {
                if (root == null || !attachToRoot) {
                    //此时如果ViewGroup==null,与attachToRoot==false将会抛出异常
                    //merge必须添加到ViewGroup中，这也是merge为什么要作为布局的根节点，它要添加到上层容器中
                    throw new InflateException("<merge /> can be used only with a valid "
                            + "ViewGroup root and attachToRoot=true");
                }

                rInflate(parser, root, inflaterContext, attrs, false);
            } else {
                // 否则创建该节点View对象
                final View temp = createViewFromTag(root, name, inflaterContext, attrs);

                ViewGroup.LayoutParams params = null;

                //如果contentParent不为null，在分析setContentView中，这里不为null
                if (root != null) {
                    // Create layout params that match root, if supplied
                    params = root.generateLayoutParams(attrs);
                    if (!attachToRoot) {
                        // Set the layout params for temp if we are not
                        // attaching. (If we are, we use addView, below)
                        temp.setLayoutParams(params);
                    }
                }

                //解析Child
                rInflateChildren(parser, temp, attrs, true);

                if (root != null && attachToRoot) {
                    //添加到ViewGroup
                    root.addView(temp, params);
                }

                if (root == null || !attachToRoot) {
                    //此时布局根节点为temp
                    result = temp;
                }
            }

        } catch (XmlPullParserException e) {
            final InflateException ie = new InflateException(e.getMessage(), e);
            ie.setStackTrace(EMPTY_STACK_TRACE);
            throw i.e
        } catch (Exception e) {
            final InflateException ie = new InflateException(parser.getPositionDescription()
                    + ": " + e.getMessage(), e);
            ie.setStackTrace(EMPTY_STACK_TRACE);
            throw i.e
        } finally {
            // Don't retain static reference on context.
            mConstructorArgs[0] = lastContext;
            mConstructorArgs[1] = null;

            Trace.traceEnd(Trace.TRACE_TAG_VIEW);
        }

        return result;
    }
}
```
找到 xml 布局文件的根节点，
（1）如果 if (type != XmlPullParser.START_TAG) 未找到根节点直接抛异常了。否则获取到该节点名称，判断
（2）如果是 merge 标签，此时需要注意参数 root 和 attachToRoot，root 必须不为null，并且 attachToRoot 必须为 true，即 merge 内容必须要添加到 root 容器中。
（3）如果不是 merge 标签，此时根据标签名 name 直接创建该 View 对象，rInflate 和 rInflateChildren 都是去解析子 View，rInflateChildren 方法实际也是调用到了 rInflate 方法：

```java
final void rInflateChildren(XmlPullParser parser, View parent, AttributeSet attrs,
        boolean finishInflate) throws XmlPullParserException, IOException {
    //还是调用rInflate方法
    rInflate(parser, parent, parent.getContext(), attrs, finishInflate);
}
```
区别在于最后一个参数 finishInflate，它的作用是标志当前 ViewGroup 树创建完成后回调其 **onFinishInflate** 方法。

如果根标签是 merge 此时 finishInflate 为 false，这也很容易理解，此时的父容器为 inflate 中传入的 ViewGroup，它是不需要再次回调 onFinishInflate() 的。该过程如下：
```java
void rInflate(XmlPullParser parser, View parent, Context context,
        AttributeSet attrs, boolean finishInflate) throws XmlPullParserException, IOException {

    final int depth = parser.getDepth();
    int type;
    boolean pendingRequestFocus = false;

    while (((type = parser.next()) != XmlPullParser.END_TAG ||
            parser.getDepth() > depth) && type != XmlPullParser.END_DOCUMENT) {

        if (type != XmlPullParser.START_TAG) {
            continue;
        }

        //获取到节点名称
        final String name = parser.getName();

        if (TAG_REQUEST_FOCUS.equals(name)) {
            pendingRequestFocus = true;
            consumeChildElements(parser);
        } else if (TAG_TAG.equals(name)) {
            parseViewTag(parser, parent, attrs);
        } else if (TAG_INCLUDE.equals(name)) {
            //include标签
            if (parser.getDepth() == 0) {
                //include如果为根节点则抛出异常了
                //include不能作为布局文件的根节点
                throw new InflateException("<include /> cannot be the root element");
            }
            parseInclude(parser, context, parent, attrs);
        } else if (TAG_MERGE.equals(name)) {
            //如果此时包含merge标签，此时也会抛出异常
            //merge只能作为布局文件的根节点
            throw new InflateException("<merge /> must be the root element");
        } else {
            //创建该节点的View对象
            final View view = createViewFromTag(parent, name, context, attrs);
            final ViewGroup viewGroup = (ViewGroup) parent;

            final ViewGroup.LayoutParams params = viewGroup.generateLayoutParams(attrs);
            rInflateChildren(parser, view, attrs, true);
            //添加到父容器
            viewGroup.addView(view, params);
        }
    }

    if (pendingRequestFocus) {
        parent.restoreDefaultFocus();
    }

    if (finishInflate) {
        //回调ViewGroup的onFinishInflate方法
        parent.onFinishInflate();
    }
}
```
while 循环部分，parser.next() 获取下一个节点，如果获取到节点名为 include，此时 parse.getDepth() == 0 表示根节点，直接抛出异常，即 <include /> 不能作为布局的根节点。

如果此时获取到节点名称为 merge，也是直接抛出异常了，即 <merge /> 只能作为布局的根节点。

否则创建该节点对应 View 对象，rInflateChildren 递归完成以上步骤。并将解析到的 View 添加到其直接父容器 viewGroup.addView()。

注意方法的最后通知调用每个 ViewGroup 的 onFinishInflate()，大家是否有注意到这其实是入栈的操作，即最顶层的 ViewGroup 最后回调 onFinishInflate()。

**createViewFromTag方法**

```java
View createViewFromTag(View parent, String name, Context context, AttributeSet attrs, boolean ignoreThemeAttr) {
    if (name.equals("view")) {
        name = attrs.getAttributeValue(null, "class");
    }

    // Apply a theme wrapper, if allowed and one is specified.
    if (!ignoreThemeAttr) {
        final TypedArray ta = context.obtainStyledAttributes(attrs, ATTRS_THEME);
        final int themeResId = ta.getResourceId(0, 0);
        if (themeResId != 0) {
            context = new ContextThemeWrapper(context, themeResId);
        }
        ta.recycle();
    }

    if (name.equals(TAG_1995)) {
        // Let's party like it's 1995!
        return new BlinkLayout(context, attrs);
    }
    try {
        View view;
        // 首先通过mFactory2加载View
        if (mFactory2 != null) {
            // 交给Factory2工程创建
            view = mFactory2.onCreateView(parent, name, context, attrs);
        } else if (mFactory != null) {
            // 其次通过mFactory工程创建
            view = mFactory.onCreateView(name, context, attrs);
        } else {
            view = null;
        }

        // 私有工厂
        if (view == null && mPrivateFactory != null) {
            view = mPrivateFactory.onCreateView(parent, name, context, attrs);
        }
        // 如果上边都没有满足，走默认
        if (view == null) {
            // 保存最后一次上下文
            final Object lastContext = mConstructorArgs[0];
            mConstructorArgs[0] = context;
            try {
                // 判断name是否包含点，表示是否是自定义控件
                // 比如如果类名是 ImageView，实际是反射创建，也就是要通过类的全限定名进行加载
                // Android 系统默认加载View目录有三个在PhoneLayoutInflater中
                if (-1 == name.indexOf('.')) {
                    view = onCreateView(parent, name, attrs);
                } else {
                    // 否则是 custom view
                    view = createView(name, null, attrs);
                }
            } finally {
                mConstructorArgs[0] = lastContext;
            }
        }
        return view;
    } catch (InflateException e) {} catch (ClassNotFoundException e) {} catch (Exception e) {}
}
```

注意，在 createViewFromTag 方法会依次判断 mFactory2、mFactory、mPrivateFactory 是否为 null。也就是会依次根据 mFactory2、mFactory、mPrivateFactory 来创建 View 对象。看下他们在 LayoutInflater 中的声明：
```java
public abstract class LayoutInflater {

    // ... 省略

    private Factory mFactory;
    private Factory2 mFactory2;
    private Factory2 mPrivateFactory;
    private Filter mFilter;

    // ... 省略
}

public interface Factory {
     public View onCreateView(String name, Context context, AttributeSet attrs);
}

public interface Factory2 extends Factory {
    public View onCreateView(String name, Context context, AttributeSet attrs);
}
```
Factory2 是在 Android 3.0 版本添加，两者功能基本一致（Factory2 优先级高于 Factory）。其实前面我们讲到 Activity 的 LayoutInflater 是通过 cloneInContext 方法创建，这一过程就是要复用它的 mFactory2、mFactory、mPrivateFactory 这样不需要再重新设置了（关联且正确配置的标准 LayoutInflater）。

Factory 只包括一个核心的 onCreateView 方法，即创建 View 对象的过程。这一特性为我们提供了 View 创建过程的 Hack 机会，例如替换某个 View 类型，动态换肤、View 复用等。这部分内容在后面高阶技巧中再详细介绍。

如果以上条件都不满足，则执行 LayoutInflater 的默认 View 创建流程，注意这里首先会根据解析到的标签名 name 是否包含 “.” ，用于判断当前标签是否属于自定义控件类型。
```java
protected View onCreateView(String name, AttributeSet attrs) throws ClassNotFoundException {
   for (String prefix : sClassPrefixList) {
       try {
           // 首先查找：android/widget目录下，如 Seekbar
           // 然后查找：android/webkit目录下，如 WebView
           // 最后查找：android/app目录下，如 SurfaceView
           View view = createView(name, prefix, attrs);
           if (view != null) {
               return view;
           }
        } catch (ClassNotFoundException e) {}
    }

    // 如果以上都不能满足，就是：android/view 目录下
    return super.onCreateView(name, attrs);
}
```

```
public final View createView(String name, String prefix, AttributeSet attrs)
            throws ClassNotFoundException, InflateException {
    // 查找name类型的的构造方法
    Constructor<? extends View> constructor = sConstructorMap.get(name);
    // verifyClassLoader方法验证是否是同一个ClassLoader
    if (constructor != null && !verifyClassLoader(constructor)) {
        constructor = null;
        // 如果ClassLoader不匹配，则删除该类型的缓存
        sConstructorMap.remove(name);
    }
    Class<? extends View> clazz = null;

    try {
        Trace.traceBegin(Trace.TRACE_TAG_VIEW, name);

        if (constructor == null) {
            // 类未在缓存中找到，通过ClassLoader根据类全限定名加载，并缓存到sConstructorMap容器
            clazz = mContext.getClassLoader().loadClass(
                        prefix != null ? (prefix + name) : name).asSubclass(View.class);

            // mFilter 可以拦截是否被允许创建该视图类的对象
            if (mFilter != null && clazz != null) {
                boolean allowed = mFilter.onLoadClass(clazz);
                if (!allowed) {
                    failNotAllowed(name, prefix, attrs);
                }
            }
            constructor = clazz.getConstructor(mConstructorSignature);
            constructor.setAccessible(true);
            // 进行缓存
            sConstructorMap.put(name, constructor);
        } else {
            // 否则判断是否设置了 Filter
            // Filter 的主要作用是拦截当前视图类是否可以创建视图对象
            if (mFilter != null) {
                // Have we seen this name before?
                Boolean allowedState = mFilterMap.get(name);
                if (allowedState == null) {
                    // New class -- remember whether it is allowed
                    clazz = mContext.getClassLoader().loadClass(
                                prefix != null ? (prefix + name) : name).asSubclass(View.class);

                    boolean allowed = clazz != null && mFilter.onLoadClass(clazz);
                    mFilterMap.put(name, allowed);
                    if (!allowed) {
                        // 这里将会直接抛出异常表示不允许创建该视图类对象
                        failNotAllowed(name, prefix, attrs);
                    }
                } else if (allowedState.equals(Boolean.FALSE)) {
                    failNotAllowed(name, prefix, attrs);
                }
             }
        }

        Object lastContext = mConstructorArgs[0];
        if (mConstructorArgs[0] == null) {
            // Fill in the context if not already within inflation.
            mConstructorArgs[0] = mContext;
        }
        Object[] args = mConstructorArgs;
        args[1] = attrs;

        // 发射创建该View对象
        final View view = constructor.newInstance(args);
        if (view instanceof ViewStub) {
            // Use the same context when inflating ViewStub later.
            final ViewStub viewStub = (ViewStub) view;
            viewStub.setLayoutInflater(cloneInContext((Context) args[0]));
        }
        mConstructorArgs[0] = lastContext;
        return view;

    } catch (NoSuchMethodException e) {
        // ... 省略所有异常报错
    } finally {
        Trace.traceEnd(Trace.TRACE_TAG_VIEW);
    }
}
```
sConstructorMap 是一个 static Map 容器，用于缓存某个 View 类的构造方法，这算是一层优化。避免每次 loadClass() 执行类的加载过程。

注意查看 ClassLoader 的 loadClass 方法，将 prefix 和 name 组成类的全限定名进行加载，如果成功加载对应类，获取它的构造方法并缓存在 sConstructorMap 容器。

mFilter 是一个 Filter 类型对象，用于决定是否允许创建某个 View 类的对象，它的声明如下：
```java
public interface Filter {
   // 参数clazz，表示即将要创建视图对象的类对象
   // 返回值 true 表示允许创建该视图类对象，否则返回 false，不允许。
   boolean onLoadClass(Class clazz);
}
```
最后通过反射 newInstance() 创建对应的 View 对象并返回。

LayoutInflater 在 View 对象的创建过程使用了大量反射，如果某个布局界面内容又较复杂，该过程耗时是不容忽视的。更极端的情况可能是某个 View 的创建过程需要执行 4 次，例如 SurfaceView，因为系统默认遍历规则依次为 android/weight、android/webkit 和 android/app，但是由于 SurfaceView 属于 android/view 目录下，故此时需要第 4 次 loadClass 才可以正确加载，这个效率会有多差！

### 1.9 ANR机制原理

**ANR(Application Not responding)**，是指应用程序未响应，Android系统对于一些事件需要在一定的时间范围内完成，如果超过预定时间能未能得到有效响应或者响应时间过长，都会造成ANR。一般地，这时往往会弹出一个提示框，告知用户当前xxx未响应，用户可选择继续等待或者Force Close。**一般找/data/anr/trace.txt (1. 主线程读写小文件、2. 主线程死锁、3.  CPU调度饥饿、4. Binder Block)**

那么哪些场景会造成ANR呢？

- Service Timeout:比如前台服务在20s内未执行完成；
- BroadcastQueue Timeout：比如前台广播在10s内未执行完成
- ContentProvider Timeout：内容提供者,在publish过超时10s;
- InputDispatching Timeout: 输入事件分发超时5s，包括按键和触摸事件。

参考： 理解Android ANR的触发原理 （http://gityuan.com/2016/07/02/android-anr/）



### 1.10 UI 渲染

**1. CPU 与 GPU**

UI 渲染还要依赖另外两个核心的硬件：CPU 和 GPU。

- CPU（Central Processing Unit，中央处理器），是计算机系统的运算和控制核心，是信息处理、程序运行的最终执行单元；
- GPU（Graphics Processin Unit，图形处理器），是一种专门用于图像运算的处理器，在计算机系统中通常被称为 "显卡"的核心部件就是 GPU。

- Rasterization 栅格化是绘制那些 Button、Shape、Path、String、Bitmap 等显示组件最基础的操作。栅格化将这些 UI 组件拆分到显示器的不同像素上进行显示。这是一个非常耗时的操作，GPU 的引入就是为了加快栅格化。

![](https://upload-images.jianshu.io/upload_images/2573196-f91e3bb3c49cadda.png?imageMogr2/auto-orient/strip|imageView2/2/w/1144/format/webp)

**2. Android 的图形组件**

![](https://upload-images.jianshu.io/upload_images/2573196-45271d6dbef1447a.png?imageMogr2/auto-orient/strip|imageView2/2/w/1168/format/webp)

- 画笔：Skia 或者 OpenGL。我们可以用 Skia 画笔绘制 2D 图形，也可以用 OpenGL 来绘制 2D / 3D 图形。正如前面所说，前者使用 CPU 绘制，后者使用 GPU 绘制。
- 画纸：Surface。所有的元素都在 Surface 这张画纸上进行绘制和渲染。在 Android 中，Window 是 View 的容器，每个窗口都会关联一个 Surface。而 WindowManager 则负责管理这些窗口，并且把它们的数据传递给 SurfaceFlinger。
- 画板：Graphic Buffer。Graphic Buffer 缓冲用于应用于应用程序图形的绘制，在 Android 4.1 之前使用的是双缓冲机制；在 Android 4.1 之后，使用的是三缓冲机制。
- 显示：SurfaceFlinger。它将 WindowManger 提供的所有 Surface，通过硬件合成器 Hardware Composer 合成并输出到显示屏。

##### 1. Android 4.0 开启硬件加速

在 Android 3.0 之前，或者没有启用硬件加速时，系统都会使用软件方式来渲染 UI。

![img](https://upload-images.jianshu.io/upload_images/2573196-0f9439ced9f93cab.png?imageMogr2/auto-orient/strip|imageView2/2/w/1200/format/webp)

整个流程如上图所示：

- Surface。每个 View 都由某一个窗口管理，而每一个窗口都会关联有一个 Surface。
- Canvas。通过 Surface 的 lock 函数获得一个 Canvas，Canvas 可以简单理解为 Skia 底层接口的封装。
- Graphic Buffer。SurfaceFlinger 会帮助我们托管一个 BufferQueue，我们从 BufferQueue 中拿到 Graphic Buffer，然后通过 Canvas 以及 Skia 将绘制内容栅格化到上面。
- SurfaceFlinger。通过 Swap Buffer 把 Front Graphic Buffer 的内容交给 SurfaceFlinger，最后硬件合成器 Hardware Composer 合成并输出到显示屏。

整个渲染流程看上去比较简单，但是正如前面所说，CPU 对于图形处理并不是那么高效，这个过程完全没有利用 GPU 的高性能。

###### [硬件加速绘制](https://links.jianshu.com/go?to=https%3A%2F%2Fdeveloper.android.google.cn%2Fguide%2Ftopics%2Fgraphics%2Fhardware-accel)

所以从 Android 3.0 开始，Android 开始支持硬件加速，但是到 Android 4.0 时才默认开启硬件加速。

![img](https://upload-images.jianshu.io/upload_images/2573196-85d6e5d6fd345aa9.png?imageMogr2/auto-orient/strip|imageView2/2/w/1200/format/webp)

硬件加速绘制与软件绘制整个流程差异非常大，最核心就是通过 GPU 完成 Graphic Buffer 的内容绘制。此外硬件绘制还引入了一个 DisplayList 的概念，每个 View 内部都有一个 DisplayList，当某个 View 需要重绘时，将它标记为 Dirty。

当需要重绘时，仅仅只需要重绘一个 View 的 DisplayList，而不是像软件绘制那样需要向上递归。这样可以大大减少绘图的操作数量，因而提高了渲染效率。

![img](https://upload-images.jianshu.io/upload_images/2573196-7c008de01c32ec18.png?imageMogr2/auto-orient/strip|imageView2/2/w/680/format/webp)

##### 

###### Triple Buffering（三缓冲机制）

在 Android 4.1 之前，Android 使用双缓冲机制。怎么理解呢？一般来说，不同的 View 或者 Activity 都会共用同一个 Window，也就是共用同一个 Surface。

而每个 Surface 都会有一个 BufferQueue 缓存队列，但是这个队列会由 SurfaceFlinger 管理，通过匿名共享内存机制与 App 应用层交互。

![img](https://upload-images.jianshu.io/upload_images/2573196-2f3faf12f7fbf6f5.png?imageMogr2/auto-orient/strip|imageView2/2/w/1200/format/webp)

整个流程如下：

- 每个 Surface 对应的 BufferQueue 内部都有两个 Graphic Buffer，一个用于绘制一个用于系那是。应用会把内容先绘制到离屏缓冲区（OffScreen Buffer），在需要显示时，才把离屏缓冲区的内容通过 Swap Buffer 复制到 Front Graphic Buffer 中。
- 这样 SurfaceFlinge 就拿到了某个 Surface 最终要显示的内容，但是同一时间我们可能会有多个 Surface。这里面可能是不同应用的 Surface，也可能是同一个应用里面类似 SurfaceView 和 TextureView，它们都会有自己单独的 Surface。
- 这个时候 SurfaceFlinger 把所有 Surface 要显示的内容统一交给 Hardware Composer，它会根据位置、Z - Order 顺序等信息合成为最终屏幕需要显示的内容，而这个内容交给系统的帧缓冲区 Frame Buffer 来显示（Frame Buffer 是非常底层的，可以理解为屏幕显示的抽象）。

如果你理解了双缓冲机制的原理，那就非常容易理解什么是三缓冲区了。如果只有两个 Graphic Buffer 缓存区 A 和 B，如果 CPU / GPU 绘制过程较长，超过了一个 VSYNC 信号周期，因为缓冲区 B 中的数据还没有准备完成，所以只能继续展示 A 缓冲区的内容，这样缓冲区 A 和 B 都分别被显示设备和 GPU 占用，CPU 无法准备下一帧的数据。

![img](https://upload-images.jianshu.io/upload_images/2573196-d8d23267c07bb5d7.png?imageMogr2/auto-orient/strip|imageView2/2/w/782/format/webp)

如果再提供一个缓冲区，CPU、GPU 和显示设备都能使用各自的缓冲区工作，互不影响。简单来说，三缓冲机制就是在双缓冲机制的基础上增加了一个 Graphic Buffer 缓冲区，这样可以最大限度的利用空闲时间，带来的坏处是多使用了一个 Graphic Buffer 所占用的内存。

![img](https://upload-images.jianshu.io/upload_images/2573196-bc03874349607be4.png?imageMogr2/auto-orient/strip|imageView2/2/w/845/format/webp)

## 二、Android 应用层

### 2.1  requestLayout、invalidate与postInvalidate 区别？

【答案】：

requestLayout 和 invalidate 都会触发整个绘制流程。但是在 measure 和 layout 过程中，只会对 flag 设置为 FORCE_LAYOUT 的情况进行重新测量和布局，而 draw 只会重绘 flag 为 dirty 的区域。

【源码分析：】

```Java
//从源码注释可以看出，如果当前View在请求布局的时候，View树正在进行布局流程的话，
//该请求会延迟到布局流程完成后或者绘制流程完成且下一次布局发现的时候再执行。
public void requestLayout() {
    if (mMeasureCache != null) mMeasureCache.clear();

    if (mAttachInfo != null && mAttachInfo.mViewRequestingLayout == null) {
        // Only trigger request-during-layout logic if this is the view requesting it,
        // not the views in its parent hierarchy
        ViewRootImpl viewRoot = getViewRootImpl();
        if (viewRoot != null && viewRoot.isInLayout()) {
            // 添加到ViewRootImpl里面的mLayoutRequesters集合之中，待ViewRootImpl执行performLayout方法的时候执行
            if (!viewRoot.requestLayoutDuringLayout(this)) {
                return;
            }
        }
        mAttachInfo.mViewRequestingLayout = this;
    }

    //为当前view设置标记位 PFLAG_FORCE_LAYOUT
    mPrivateFlags |= PFLAG_FORCE_LAYOUT;
    mPrivateFlags |= PFLAG_INVALIDATED;

    if (mParent != null && !mParent.isLayoutRequested()) {
        //向父容器请求布局
        mParent.requestLayout();
    }
}
```

先看**View#measure**方法：

```Java
public final void measure(int widthMeasureSpec, int heightMeasureSpec) {
     ...

    if ((mPrivateFlags & PFLAG_FORCE_LAYOUT) == PFLAG_FORCE_LAYOUT ||
            widthMeasureSpec != mOldWidthMeasureSpec ||
            heightMeasureSpec != mOldHeightMeasureSpec) {
        ...
        if (cacheIndex < 0 || sIgnoreMeasureCache) {
            // measure ourselves, this should set the measured dimension flag back
            onMeasure(widthMeasureSpec, heightMeasureSpec);
            mPrivateFlags3 &= ~PFLAG3_MEASURE_NEEDED_BEFORE_LAYOUT;
        } 
        ...
        mPrivateFlags |= PFLAG_LAYOUT_REQUIRED;
    }
}
```

首先是判断一下标记位，如果当前View的标记位为**PFLAG_FORCE_LAYOUT**，那么就会进行测量流程，调用onMeasure，对该View进行测量，接着最后为标记位设置为**PFLAG_LAYOUT_REQUIRED**,这个标记位的作用就是在View的layout流程中，如果当前View设置了该标记位，则会进行布局流程。

看如下**View#layout**源码：

```Java
public void layout(int l, int t, int r, int b) {
    ...
    //判断标记位是否为PFLAG_LAYOUT_REQUIRED，如果有，则对该View进行布局
    if (changed || (mPrivateFlags & PFLAG_LAYOUT_REQUIRED) == PFLAG_LAYOUT_REQUIRED) {
        onLayout(changed, l, t, r, b);
        //onLayout方法完成后，清除PFLAG_LAYOUT_REQUIRED标记位
        mPrivateFlags &= ~PFLAG_LAYOUT_REQUIRED;
        ListenerInfo li = mListenerInfo;
        if (li != null && li.mOnLayoutChangeListeners != null) {
            ArrayList<OnLayoutChangeListener> listenersCopy =
                    (ArrayList<OnLayoutChangeListener>)li.mOnLayoutChangeListeners.clone();
            int numListeners = listenersCopy.size();
            for (int i = 0; i < numListeners; ++i) {
                listenersCopy.get(i).onLayoutChange(this, l, t, r, b, oldL, oldT, oldR, oldB);
            }
        }
    }

    //最后清除PFLAG_FORCE_LAYOUT标记位
    mPrivateFlags &= ~PFLAG_FORCE_LAYOUT;
    mPrivateFlags3 |= PFLAG3_IS_LAID_OUT;
}
```

 - invalidate

**View#invalidate**方法

```Java
public void invalidate() {
    invalidate(true);
}
void invalidate(boolean invalidateCache) {
    invalidateInternal(0, 0, mRight - mLeft, mBottom - mTop, invalidateCache, true);
}
void invalidateInternal(int l, int t, int r, int b, boolean invalidateCache,
        boolean fullInvalidate) {
    //这里判断该子View是否可见或者是否处于动画中
    if (skipInvalidate()) {
        return;
    }

    //根据View的标记位来判断该子View是否需要重绘，假如View没有任何变化，那么就不需要重绘
    if ((mPrivateFlags & (PFLAG_DRAWN | PFLAG_HAS_BOUNDS)) == (PFLAG_DRAWN | PFLAG_HAS_BOUNDS)
            || (invalidateCache && (mPrivateFlags & PFLAG_DRAWING_CACHE_VALID) == PFLAG_DRAWING_CACHE_VALID)
            || (mPrivateFlags & PFLAG_INVALIDATED) != PFLAG_INVALIDATED
            || (fullInvalidate && isOpaque() != mLastIsOpaque)) {
        if (fullInvalidate) {
            mLastIsOpaque = isOpaque();
            mPrivateFlags &= ~PFLAG_DRAWN;
        }

        //设置PFLAG_DIRTY标记位
        mPrivateFlags |= PFLAG_DIRTY;

        if (invalidateCache) {
            mPrivateFlags |= PFLAG_INVALIDATED;
            mPrivateFlags &= ~PFLAG_DRAWING_CACHE_VALID;
        }

        //把需要重绘的区域传递给父容器
        final AttachInfo ai = mAttachInfo;
        final ViewParent p = mParent;
        if (p != null && ai != null && l < r && t < b) {
            final Rect damage = ai.mTmpInvalRect;
            damage.set(l, t, r, b);
            //调用父容器的方法，向上传递事件
            p.invalidateChild(this, damage);
        }
        ...
    }
}
```

**ViewGroup#invalidateChild**：

```Java
public final void invalidateChild(View child, final Rect dirty) {
    //设置 parent 等于自身
    ViewParent parent = this;
    ...
		//调用ViewGrup的invalidateChildInParent，如果已经达到最顶层view,则调用ViewRootImpl
  	//的invalidateChildInParent。
    parent = parent.invalidateChildInParent(location, dirty);
}
```

**ViewRootImpl#invalidateChildInParent**

```Java
@Override
public ViewParent invalidateChildInParent(int[] location, Rect dirty) {
    checkThread();
    if (dirty == null) {
        invalidate();
        return null;
    } else if (dirty.isEmpty() && !mIsAnimating) {
        return null;
    }
    localDirty.union(dirty.left, dirty.top, dirty.right, dirty.bottom);
    final float appScale = mAttachInfo.mApplicationScale;
    final boolean intersected = localDirty.intersect(0, 0,
            (int) (mWidth * appScale + 0.5f), (int) (mHeight * appScale + 0.5f));
    if (!mWillDrawSoon && (intersected || mIsAnimating)) {
        scheduleTraversals(); // 触发View的工作流程
    }
    return null;
}
```

由于没有添加measure和layout的标记位，因此measure、layout流程不会执行，而是直接从draw流程开始。

**总结一下invalidate方法，当子View调用了invalidate方法后，会为该View添加一个标记位，同时不断向父容器请求刷新，父容器通过计算得出自身需要重绘的区域，直到传递到ViewRootImpl中，最终触发performTraversals方法，进行开始View树重绘流程(只绘制需要重绘的视图)。**

 - postInvalidate

这个方法与invalidate方法的作用是一样的，都是使View树重绘，但两者的使用条件不同，postInvalidate是在非UI线程中调用，invalidate则是在UI线程中调用。

```Java
public void postInvalidate() {
    postInvalidateDelayed(0);
}

public void postInvalidateDelayed(long delayMilliseconds) {
    final AttachInfo attachInfo = mAttachInfo;
    if (attachInfo != null) {
        attachInfo.mViewRootImpl.dispatchInvalidateDelayed(this, delayMilliseconds);
    }
}

//ViewRootImpl#dispatchInvalidateDelayed方法
public void dispatchInvalidateDelayed(View view, long delayMilliseconds) {
    Message msg = mHandler.obtainMessage(MSG_INVALIDATE, view);
    mHandler.sendMessageDelayed(msg, delayMilliseconds);
}

final ViewRootHandler mHandler = new ViewRootHandler();

final class ViewRootHandler extends Handler {
        @Override
        public String getMessageName(Message message) {
            ....
        }

        @Override
        public void handleMessage(Message msg) {
            switch (msg.what) {
            case MSG_INVALIDATE:
                ((View) msg.obj).invalidate();
                break;
            ...
        }
    }
}
```



**总结**：一般来说，如果View确定自身不再适合当前区域，比如说它的LayoutParams发生了改变，需要父布局对其进行重新测量、布局、绘制这三个流程，往往使用requestLayout。而invalidate则是刷新当前View，使当前View进行重绘，不会进行测量、布局流程，因此如果View只需要重绘而不需要测量，布局的时候，使用invalidate方法往往比requestLayout方法更高效。



### 2.2  View 相关

### 2.2.1 View测量布局绘制整体流程

### （1）MeasureSpec是什么?

MeasureSpec是一个大小跟模式的组合值,MeasureSpec中的值是一个整型（32位）将size和mode打包成一个Int型，其中高两位是mode，后面30位存的是size，为了减少对象的分配开支所以使用了int类型去进行存储。一定要注意的是`MeasureSpec是父View对子View的期望宽高要求`，可以认为是父View传递给子View的。

**SpecMode有三类**，每一类都表示特殊的含义，如下所示：

1. **`UNSPECIFIED`**： 父容器不对View有任何限制，要多大给多大，这种情况一般用于系统内部，表示一种测量的状态。 (如ListView或ScrollView)
2. **`EXACTLY`** ：一个明确的大小值，如XXdp或match_parent
3. **`AT_MOST`** ：对应于LayoutParams中的wrap_content。

### （2）LayoutParams是什么？

其实其中保存的就是我们XML文件对View的赋值。

**具体分为三种**：

1. **`LayoutParams.MATCH_PARENT`**：精确模式，大小就是窗口的大小；
2. **`LayoutParams.WRAP_CONTENT`**：最大模式，大小不定，但是不能超过窗口的大小；
3. **`具体的大小值（比如100dp）`**：精确模式，大小为LayoutParams中指定的大小。

（3）View的测量流程(Measure)

```Java
protected void onMeasure(int parentWidthMeasureSpec, int parentHeightMeasureSpec) {
    for (int i = 0; i < getChildCount(); i++) {
        View child = getChildAt(i);
        //获取子View的LayoutParams
        final MarginLayoutParams lp = (MarginLayoutParams) child.getLayoutParams();
        //根据子View自身的LayoutParams和父View的MeasureSpec和可用空间获取子View自身的MeasureSpec
        //获取宽度MeasureSpec
        final int childWidthMeasureSpec = getChildMeasureSpec(parentWidthMeasureSpec,
                mPaddingLeft + mPaddingRight + lp.leftMargin + lp.rightMargin
                        + widthUsed, lp.width);
        //获取高度MeasureSpec
        final int childHeightMeasureSpec = getChildMeasureSpec(parentHeightMeasureSpec,
                mPaddingTop + mPaddingBottom + lp.topMargin + lp.bottomMargin
                        + heightUsed, lp.height);
        //根据父View对子View的期望MeasureSpec结合自身的规则进行最终的测量得出自身的期望宽高
        child.measure(childWidthMeasureSpec, childHeightMeasureSpec);
        widthUsed += child.getMeasuredWidth();
        heightUsed += child.getMeasuredHeight();
    }
    //给父View设置上最终的期望宽高
    setMeasuredDimension(widthUsed, heightUsed);
}

// 在这个方法中子View根据自身的LayoutParams和父View自身的MeasureSpec及可用空间获取子View自身的MeasureSpec。
public static int getChildMeasureSpec(int spec, int padding, int childDimension) {
    int specMode = MeasureSpec.getMode(spec);
    int specSize = MeasureSpec.getSize(spec);

    int size = Math.max(0, specSize - padding);

    int resultSize = 0;
    int resultMode = 0;

    switch (specMode) {
        // Parent has imposed an exact size on us
        case MeasureSpec.EXACTLY:
            if (childDimension >= 0) {
                resultSize = childDimension;
                resultMode = MeasureSpec.EXACTLY;
            } else if (childDimension == LayoutParams.MATCH_PARENT) {
                // Child wants to be our size. So be it.
                resultSize = size;
                resultMode = MeasureSpec.EXACTLY;
            } else if (childDimension == LayoutParams.WRAP_CONTENT) {
                // Child wants to determine its own size. It can't be
                // bigger than us.
                resultSize = size;
                resultMode = MeasureSpec.AT_MOST;
            }
            break;

        // Parent has imposed a maximum size on us
        case MeasureSpec.AT_MOST:
            if (childDimension >= 0) {
                // Child wants a specific size... so be it
                resultSize = childDimension;
                resultMode = MeasureSpec.EXACTLY;
            } else if (childDimension == LayoutParams.MATCH_PARENT) {
                // Child wants to be our size, but our size is not fixed.
                // Constrain child to not be bigger than us.
                resultSize = size;
                resultMode = MeasureSpec.AT_MOST;
            } else if (childDimension == LayoutParams.WRAP_CONTENT) {
                // Child wants to determine its own size. It can't be
                // bigger than us.
                resultSize = size;
                resultMode = MeasureSpec.AT_MOST;
            }
            break;

        // Parent asked to see how big we want to be
        case MeasureSpec.UNSPECIFIED:
            if (childDimension >= 0) {
                // Child wants a specific size... let him have it
                resultSize = childDimension;
                resultMode = MeasureSpec.EXACTLY;
            } else if (childDimension == LayoutParams.MATCH_PARENT) {
                // Child wants to be our size... find out how big it should
                // be
                resultSize = View.sUseZeroUnspecifiedMeasureSpec ? 0 : size;
                resultMode = MeasureSpec.UNSPECIFIED;
            } else if (childDimension == LayoutParams.WRAP_CONTENT) {
                // Child wants to determine its own size.... find out how
                // big it should be
                resultSize = View.sUseZeroUnspecifiedMeasureSpec ? 0 : size;
                resultMode = MeasureSpec.UNSPECIFIED;
            }
            break;
    }
    //noinspection ResourceType
    return MeasureSpec.makeMeasureSpec(resultSize, resultMode);
}
```

在最外层的DecorView中，有这样一段代码:

```Java
private void performTraversals() {
    ......
    int childWidthMeasureSpec = getRootMeasureSpec(mWidth, lp.width);
    int childHeightMeasureSpec = getRootMeasureSpec(mHeight, lp.height);
    ......
    mView.measure(childWidthMeasureSpec, childHeightMeasureSpec);
    ......
    mView.layout(0, 0, mView.getMeasuredWidth(), mView.getMeasuredHeight());
    ......
    mView.draw(canvas);
    ......
}

private static int getRootMeasureSpec(int windowSize, int rootDimension) {
    int measureSpec;
    switch (rootDimension) {
    case ViewGroup.LayoutParams.MATCH_PARENT:
       measureSpec = MeasureSpec.makeMeasureSpec(windowSize,MeasureSpec.EXACTLY);
       break;
       ......
  	}
    return measureSpec;
}
```

可以看到我们最外层的View也就是DecorView中根据getRootMeasureSpec这个方法获取的**MeasureSpec的Mode是EXACTLY,size是屏幕的宽高。** 也就是说我们最外层的DecorView中默认的宽高就是屏幕的宽高，EXACTLY代表固定大小。

**子View测量**

```java
protected void onMeasure(int widthMeasureSpec, int heightMeasureSpec) {    
    setMeasuredDimension(getDefaultSize(getSuggestedMinimumWidth(), widthMeasureSpec),
                     getDefaultSize(getSuggestedMinimumHeight(), heightMeasureSpec));
 }

// mMinWidth ，也就是android:minWidth 这个属性所指定的值，这个值可以是0
// 如果View 设置了背景，则返回mMinWidth 与背景的最小宽度这两者的最大值。
protected int getSuggestedMinimumWidth() {
    return (mBackground == null) ? mMinWidth : max(mMinWidth, mBackground.getMinimumWidth());
}

public static int getDefaultSize(int size, int measureSpec) {
    int result = size;
    int specMode = MeasureSpec.getMode(measureSpec);
    int specSize = MeasureSpec.getSize(measureSpec);
    switch (specMode) {
    case MeasureSpec.UNSPECIFIED:
        result = size;
        break;
    case MeasureSpec.AT_MOST:
    case MeasureSpec.EXACTLY:
        result = specSize;
        break;
    }
    return result;
}
```

**Layout布局过程**

Layout的作用是ViewGroup用来确定子元素的位置，当ViewGroup的位置被确定后，它在onLayout中会遍历所有的子元素并调用其layout方法，在layout方法中的onLayout方法又会被调用。
layout方法中会调用setFrame方法保存其在ViewGroup中的位置，自定义ViewGroup的时候必须重写OnLayout方法，在其中进行子View位置的设置。

```java
@Override
protected void onLayout(boolean changed, int l, int t, int r, int b) {
    for (int i = 0; i < getChildCount(); i++) {
        View child = getChildAt(i);
        child.layout(l, t, r,b);
    }
} 
```

**Draw过程**

View的绘制主要分为四部分：
 - 1. **绘制背景background.draw(canvas)。**
 - 2. **绘制自己（onDraw）。**
 - 3. **绘制children（dispatchDraw）。**
 - 4. **绘制装饰（onDrawScrollBars）。**

dispatchDraw(canvas) 方法是用来绘制子View的，View.java 的dispatchDraw()方法是一个空方法,因为View没有子View,不需要实现dispatchDraw ()方法，ViewGroup就不一样了，它实现了dispatchDraw ()方法并在其中遍历子View然后调用子View的draw()方法。
当我们自定义ViewGroup的时候默认是不会执行OnDraw方法的（ViewGroup默认调用了setWillNotDraw（true），因为系统默认认为我们不会在ViewGroup中绘制内容），我们如果需要进行绘制可以在dispatchDraw中去进行或者调用setWillNotDraw(false)方法。
从setWillNotDraw这个方法的注释中可以看出，如果一个View不需要绘制任何内容，那么设置这个标记位为true以后，系统会进行相应的优化。默认情况下，View没有启用这个优化标记位，但是ViewGroup会默认启用这个优化标记位。这个标记位对实际开发的意义是：当我们的自定义控件继承于ViewGroup并且本身不具备绘制功能时，就可以开启这个标记位从而便于系统进行后续的优化。当然，当明确知道一个ViewGroup需要通过onDraw来绘制内容时，我们需要显式地关闭WILL_NOT_DRAW这个标记位。

**问题一：getWidth，getMeasureWidth的区别**
首先要明确一点，测量得到的宽高并不一定是View的最终宽高，当measure执行完毕后（准确的是我们在onMeasure中调用setMeasuredDimension(width,height)方法后）我们就可以得到View的一个期望宽高，通常情况下期望宽高是和最终的宽高相同的，但是也有特殊情况(比如在layout方法最终赋值View宽高的时候手动的修改值而不用测量得到的值)。

- getMeasureWidth()方法在measure()过程结束后就可以获取到了，另外，getMeasureWidth()方法中的值是通过setMeasuredDimension()方法来进行设置的。

- getWidth()方法要在layout()过程结束后才能获取到，当在layout方法中调用setFrame()后就可以获取此值了，这个值是View的真实宽高。

getWidth()方法中的值则是通过视图右边的坐标减去左边的坐标计算出来的。

```java
public final int getWidth() {
    return mRight - mLeft;
}
```

**问题二：requestLayout()、invalidate()与postInvalidate()有什么区别？**
invalidate和postInvalidate都是调用onDraw()方法，然后去达到重绘view的目的。
invalidate()用于主线程，postInvalidate()用于子线程， postInvalidate的原理其实就是通过主线程的handler完成线程的调度最终在主线程中调用invalidate方法。
requestLayout()会调用measure和layout方法，当View的大小位置需要改变的时候调用。如果view的大小发生了变化那么requestlayout也会调用draw()方法。

**问题三：获取控件宽高的几种方法**
1.onWindowFocusChanged
这个方法会被调用多次，在View初始化完毕后会调用，当Activity的窗口得到焦点和失去焦点都会被调用一次（Activity继续执行和暂停执行时）。

2.ViewTreeObserver
当View树的状态发生改变或者View树内部的View可见性发现改变时，onGlobalLayout方法将被回调。

3.View.post（new Runnble）
内部分两种情况:

 - 第一种View已经完成测绘（这种直接调用主线程handler.post(new Runnable)发送一个Message并回调给Runnble处理）
 - 第二种View没有完成测绘，这种会先将Runnble任务通过数组保存下来，当View开始测绘时（ViewRootImpl.performTraversals()）会将包存下来的Runnble任务通过主线程handler进行发送消息，由于消息在messagequeue中是串行处理的，所以view.post的Runnble任务会在view的测绘完成后在开始执行其自身的消息，这时View已经完成测绘，自然就可以获取到宽高了

**问题四：常用布局测量流程**

 - LinearLayout设置权重测量流程
 第一次循环算出所有子View的高度和，然后用Linearlayout自身高度-已用高度算出剩余高度并根据剩余高度/总权重算出每一份权重的大小，第二次循环给设置了权重的View根据权重设置的值分配大小。
 - FrameLayout测量过程
FrameLayout只会测量一次，计算出所有子View的宽高之后，如果FrameLayout自身MeasureSpec.MODE=EXACTLY,那么它最终宽高就是设置的值，如果是MeasureSpec.MODE=AT_MOST(wrap_content)的话那么最终宽高会选取所有子View中的最大宽和最大高作为最终宽高。
 - RelativeLayout测量过程
在OnMeasure中会测量两次子View，第一次水平方向根据水平方向规则(toLeft,toBottom等)测量获取子View左右值（mLeft,mRight），高度可认为设置为最大值。第二次测量根据竖直方向的规则(Above,Bottom等)测量获取子View上下值(mTop,mBottom)。

**问题五：`View`和`SurfaceView`的区别**

1 . View适用于主动更新的情况，而SurfaceView则适用于被动更新的情况，比如频繁刷新界面。

2 . View在主线程中对页面进行刷新，而SurfaceView则开启一个子线程来对页面进行刷新。

3 . View在绘图时没有实现双缓冲机制，SurfaceView在底层机制中就实现了双缓冲机制，有独立的Surface。

```java
public class SurfaceViewTemplate extends SurfaceView implements SurfaceHolder.Callback, Runnable {
    private SurfaceHolder mSurfaceHolder;
    //绘图的Canvas
    private Canvas mCanvas;
    //子线程标志位
    private boolean mIsDrawing;
    public SurfaceViewTemplate(Context context) {
        this(context, null);
    }

    public SurfaceViewTemplate(Context context, AttributeSet attrs) {
        this(context, attrs, 0);
    }

    public SurfaceViewTemplate(Context context, AttributeSet attrs, int defStyleAttr) {
        super(context, attrs, defStyleAttr);
        initView();
    }

    @Override
    public void surfaceCreated(SurfaceHolder holder) {
        mIsDrawing = true;
        //开启子线程
        new Thread(this).start();
    }

    @Override
    public void surfaceChanged(SurfaceHolder holder, int format, int width, int height) {

    }

    @Override
    public void surfaceDestroyed(SurfaceHolder holder) {
        mIsDrawing = false;
    }

    @Override
    public void run() {
        while (mIsDrawing){
            drawSomething();
        }
    }
    //绘图逻辑
    private void drawSomething() {
        try {
            //获得canvas对象
            mCanvas = mSurfaceHolder.lockCanvas();
            //绘制背景
            mCanvas.drawColor(Color.WHITE);
            //绘图
        }catch (Exception e){

        }finally {
            if (mCanvas != null){
                //释放canvas对象并提交画布
                mSurfaceHolder.unlockCanvasAndPost(mCanvas);
            }
        }
    }

    /**
     * 初始化View
     */
    private void initView(){
        mSurfaceHolder = getHolder();
        mSurfaceHolder.addCallback(this);
        setFocusable(true);
        setKeepScreenOn(true);
        setFocusableInTouchMode(true);
    }
}
```

(1) 通过`lockCanvas()`方法获得Canvas对象

(2) 在子线程中使用Canvas对象进行绘制

(3) 使用`unlockCanvasAndPost()`方法将画布内容进行提交

**注意: `lockCanvas()` 方法获得的Canvas对象仍然是上次绘制的对象，由于我们是不断进行绘制，但是每次得到的Canvas对象都是第一次创建的Canvas对象。**

参考：面试攻克-View相关知识点： https://juejin.cn/post/6844903842971123725
