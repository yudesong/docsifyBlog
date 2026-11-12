---
title: Android部分复习下
tags: Android
---

## 二、Android 应用层

### 2.3 消息机制

**Handler**

```java
public class Handler {
    public void handleMessage(Message msg) {}
    public interface Callback {
        public boolean handleMessage(Message msg);
    }
    
    public void dispatchMessage(Message msg) {
        if (msg.callback != null) {
            handleCallback(msg); //  执行Runnanle.run
        } else {
            if (mCallback != null) {
                if (mCallback.handleMessage(msg)) {
                    return; // 如果mCallback.handleMessage 返回true则直接返回
                }
            }
            handleMessage(msg); // 普通的handleMessage方法
        }
    }    
    
    public Handler() {  // 默认Callbackk = null并且为同步消息
        this(null, false);
    }
    
    public Handler(Callback callback, boolean async) {
        mLooper = Looper.myLooper();  // 为当前线程关联一个Looper对象
        if (mLooper == null) {
            throw new RuntimeException(
                "Can't create handler inside thread " + Thread.currentThread()
                        + " that has not called Looper.prepare()");
        }
        mQueue = mLooper.mQueue;
        mCallback = callback;
        mAsynchronous = async;
    }
    ////// post Runnable
    public final boolean post(Runnable r) {
       return sendMessageDelayed(getPostMessage(r), 0);
    }
    private static Message getPostMessage(Runnable r) {
        Message m = Message.obtain();
        m.callback = r;
        return m;
    }    
    
    //////// sendEmptyMessage
    public final boolean sendEmptyMessage(int what) {
        return sendEmptyMessageDelayed(what, 0);
    }    
    public final boolean sendEmptyMessageDelayed(int what, long delayMillis) {
        Message msg = Message.obtain();
        msg.what = what;
        return sendMessageDelayed(msg, delayMillis);
    }    
    public final boolean sendMessageDelayed(Message msg, long delayMillis) {
        if (delayMillis < 0) {
            delayMillis = 0;
        }
        return sendMessageAtTime(msg, SystemClock.uptimeMillis() + delayMillis);
    }
    public boolean sendMessageAtTime(Message msg, long uptimeMillis) {
        MessageQueue queue = mQueue;
        if (queue == null) {
            RuntimeException e = new RuntimeException(
                    this + " sendMessageAtTime() called with no mQueue");
            return false;
        }
        return enqueueMessage(queue, msg, uptimeMillis);
    }    
    private boolean enqueueMessage(MessageQueue queue, Message msg, long uptimeMillis) {
        msg.target = this;
        if (mAsynchronous) {
            msg.setAsynchronous(true);
        }
        return queue.enqueueMessage(msg, uptimeMillis);
    }    
}
```

**Looper 对象**

```java
public final class Looper {
    static final ThreadLocal<Looper> sThreadLocal = new ThreadLocal<Looper>();
    private static Looper sMainLooper;    
    final MessageQueue mQueue;
    final Thread mThread;
    
    public static void prepare() {
        prepare(true);  // 默认都是可以退出的消息
    }
    private static void prepare(boolean quitAllowed) {
        if (sThreadLocal.get() != null) {
            throw new RuntimeException("Only one Looper may be created per thread");
        }
        sThreadLocal.set(new Looper(quitAllowed));
    }
    // 主线程消息不能退出
    public static void prepareMainLooper() {
        prepare(false);
        synchronized (Looper.class) {
            if (sMainLooper != null) {
                throw new IllegalStateException("The main Looper has already been prepared.");
            }
            sMainLooper = myLooper();
        }
    }
    public static Looper getMainLooper() {
        synchronized (Looper.class) {
            return sMainLooper;
        }
    }
    // 必须先初始化才能够使用
    public static @Nullable Looper myLooper() {
        return sThreadLocal.get();
    }
    
    public static @NonNull MessageQueue myQueue() {
        return myLooper().mQueue;
    }    
    
    public static void loop() {
        final Looper me = myLooper();
        if (me == null) {
            throw new RuntimeException("No Looper; Looper.prepare() wasn't called on this thread.");
        }
        final MessageQueue queue = me.mQueue;
        for (;;) {
            Message msg = queue.next(); // might block
            if (msg == null) {
                return;
            }
            // This must be in a local variable, in case a UI event sets the logger
            final Printer logging = me.mLogging;
            if (logging != null) {
                logging.println(">>>>> Dispatching to " + msg.target + " " +
                        msg.callback + ": " + msg.what);
            }
            try {
                msg.target.dispatchMessage(msg);
                dispatchEnd = needEndTime ? SystemClock.uptimeMillis() : 0;
            } finally {}

            if (logging != null) {
                logging.println("<<<<< Finished to " + msg.target + " " + msg.callback);
            }
            msg.recycleUnchecked();
        }
    }    
}
```

**MessageQueue**

```java
public final class MessageQueue {
    private native static void nativeWake(long ptr);
    
    MessageQueue(boolean quitAllowed) {
        mQuitAllowed = quitAllowed;
        mPtr = nativeInit();
    }    
    
    private final ArrayList<IdleHandler> mIdleHandlers = new ArrayList<IdleHandler>();
   
	public static interface IdleHandler {    
    	boolean queueIdle();
    }
    
    public void addIdleHandler(@NonNull IdleHandler handler) {
        if (handler == null) {
            throw new NullPointerException("Can't add a null IdleHandler");
        }
        synchronized (this) {
            mIdleHandlers.add(handler);
        }
    }    
    
    public int postSyncBarrier() {
        return postSyncBarrier(SystemClock.uptimeMillis());
    }
    
    private int postSyncBarrier(long when) {
        synchronized (this) {
            final int token = mNextBarrierToken++;
            //注意这里，在创建Message的时候，并没有给Message设置target（Handler）属性
            final Message msg = Message.obtain();
            msg.markInUse();
            msg.when = when;
            msg.arg1 = token;
            //MessageQueue中存储的Message是一个链式结构
            Message prev = null;
            Message p = mMessages;
            //根据Message的时间进行排序，排序越靠前的消息，when属性的值越小，越早被执行
            if (when != 0) {
                while (p != null && p.when <= when) {
                    prev = p;
                    p = p.next;
                }
            }
            if (prev != null) { // invariant: p == prev.next
                msg.next = p;
                prev.next = msg;
            } else {
                msg.next = p;
                mMessages = msg;
            }
            return token;
        }
    }
    
    Message next() {
        final long ptr = mPtr;
        if (ptr == 0) {
            return null;
        }

        int pendingIdleHandlerCount = -1; // 空闲消息首次执行
        int nextPollTimeoutMillis = 0;    // 立刻唤醒
        for (;;) {
            nativePollOnce(ptr, nextPollTimeoutMillis);
            synchronized (this) {
                final long now = SystemClock.uptimeMillis();
                Message prevMsg = null;
                Message msg = mMessages;
                if (msg != null && msg.target == null) {
                    // 如果对头是同步屏障，则寻找第一个异步消息
                    do {
                        prevMsg = msg;
                        msg = msg.next;
                    } while (msg != null && !msg.isAsynchronous());
                }
                if (msg != null) {
                    if (now < msg.when) {
                        // 时间没到，设置下一次唤醒时间
                        nextPollTimeoutMillis = (int) Math.min(msg.when - now, Integer.MAX_VALUE);
                    } else {
                        // 找到消息，断开连接
                        mBlocked = false;
                        if (prevMsg != null) {
                            prevMsg.next = msg.next;
                        } else {
                            mMessages = msg.next;
                        }
                        msg.next = null;
                        msg.markInUse();
                        return msg;
                    }
                } else {
                    nextPollTimeoutMillis = -1;
                }
                if (mQuitting) {
                    dispose();
                    return null;
                }
                if (pendingIdleHandlerCount < 0
                        && (mMessages == null || now < mMessages.when)) {
                    pendingIdleHandlerCount = mIdleHandlers.size();
                }
                if (pendingIdleHandlerCount <= 0) {
                    mBlocked = true;
                    continue;
                }

                if (mPendingIdleHandlers == null) {
                    mPendingIdleHandlers = new IdleHandler[Math.max(pendingIdleHandlerCount, 4)];
                }
                mPendingIdleHandlers = mIdleHandlers.toArray(mPendingIdleHandlers);
            }

            for (int i = 0; i < pendingIdleHandlerCount; i++) {
                final IdleHandler idler = mPendingIdleHandlers[i];
                mPendingIdleHandlers[i] = null; // release the reference to the handler

                boolean keep = false;
                try {
                    keep = idler.queueIdle();
                } catch (Throwable t) {}
                
                if (!keep) {
                    synchronized (this) {
                        mIdleHandlers.remove(idler);
                    }
                }
            }

            // 重置标记位为0，下次就会再重复执行
            pendingIdleHandlerCount = 0;
            nextPollTimeoutMillis = 0;
        }
    }    
}
```

**Message**

```java
public final class Message implements Parcelable {
    public int what;
    Handler target;
    Runnable callback;
    Message next;
    ////// Message共享池
    private static Message sPool;
    private static int sPoolSize = 0;
    private static final int MAX_POOL_SIZE = 50;
    
    public static final Object sPoolSync = new Object();
    public static Message obtain() {
        synchronized (sPoolSync) {
            if (sPool != null) {
                Message m = sPool;
                sPool = m.next;
                m.next = null;
                m.flags = 0; // clear in-use flag
                sPoolSize--;
                return m;
            }
        }
        return new Message();
    }
    
    void recycleUnchecked() {
        flags = FLAG_IN_USE;
        what = 0;
        arg1 = 0;
        arg2 = 0;
        obj = null;
        replyTo = null;
        sendingUid = -1;
        when = 0;
        target = null;
        callback = null;
        data = null;

        synchronized (sPoolSync) {
            if (sPoolSize < MAX_POOL_SIZE) {
                next = sPool;
                sPool = this;
                sPoolSize++;
            }
        }
    }    
}
```

**问题一：屏障消息和普通消息区别？**

 - 1.同步屏障消息和普通的同步异步消息的区别是，同步屏障消息没有target属性，因为同步屏障消息的作用是屏蔽同步消息从而保证异步消息优先执行的。
 - 2.同步屏障消息和普通消息一样，也是根据时间来插入到消息队列中的适当位置，并且只会挡住它后面的同步消息的分发。
 - 3.postSyncBarrier方法返回值是一个int类型，该数值可以用作撤销同步屏障

### 2.4 RecyclerView 缓存机制

参考： https://cloud.tencent.com/developer/article/1005658

![](https://upload-images.jianshu.io/upload_images/7866586-921306270df56c0f.jpg?imageMogr2/auto-orient/strip|imageView2/2/w/703/format/webp)

https://www.jianshu.com/p/e44961f8add5

```java
public final class Recycler {
    final ArrayList<ViewHolder> mAttachedScrap = new ArrayList<>();
    ArrayList<ViewHolder> mChangedScrap = null;

    final ArrayList<ViewHolder> mCachedViews = new ArrayList<ViewHolder>();

    private final List<ViewHolder>
            mUnmodifiableAttachedScrap = Collections.unmodifiableList(mAttachedScrap);

    private int mRequestedCacheMax = DEFAULT_CACHE_SIZE;
    int mViewCacheMax = DEFAULT_CACHE_SIZE;

    RecycledViewPool mRecyclerPool;
		
  	public static class RecycledViewPool {
        private static final int DEFAULT_MAX_SCRAP = 5;
        static class ScrapData {
            final ArrayList<ViewHolder> mScrapHeap = new ArrayList<>();
            int mMaxScrap = DEFAULT_MAX_SCRAP;
            long mCreateRunningAverageNs = 0;
            long mBindRunningAverageNs = 0;
        }
        SparseArray<ScrapData> mScrap = new SparseArray<>();    	
    }
    
    
    private ViewCacheExtension mViewCacheExtension;

    static final int DEFAULT_CACHE_SIZE = 2;
    ...
    }
    类的结构也比较清楚，这里可以清楚的看到我们后面讲到的四级缓存机制所用到的类都在这里可以看到：
    * 1.一级缓存：mAttachedScrap
    * 2.二级缓存：mCacheViews
    * 3.三级缓存：mViewCacheExtension
    * 4.四级缓存：mRecyclerPool
```

####  2.4.1  RecyclerView第一次layout时，会发生预布局pre-layout吗？

第一次布局时，并不会触发pre-layout。pre-layout只会在每次notifychange时才会被触发，目的是通过saveOldPosition方法将屏幕中各位置上的ViewHolder的坐标记录下来，并在重新布局之后，**通过对比实现Item的动画效果**

#### 2.4.2 VewHolder何时被缓存到RecycledViewPool中？

主要有以下2种情况：

1. 当ItemView被滑动出屏幕时，并且CachedView已满，则ViewHolder会被缓存到RecycledViewPool中
2. 当数据发生变动时，执行完disappearrance的ViewHolder会被缓存到RecycledViewPool中

#### 2.4.3 CachedView和RecycledViewPool的关系

 当一个ItemView被滑动滚出屏幕之后，默认会先被保存在CachedView中。CachedView的默认大小为2，可以通过 setItemViewCacheSize 方法修改它的值。当CachedView已满后，后续有新的ItemView从屏幕内滑出时，会迫使CachedView根据FIFO规则，将之前的缓存的ViewHolder转移到RecycledViewPool中


#### 2.4.4  CachedView和RecycledViewPool两者区别

缓存到CachedView中的ViewHolder并不会清理相关信息(比如position、state等)，因此刚移出屏幕的ViewHolder，再次被移回屏幕时，只要从CachedView中查找并显示即可，不需要重新绑定(bindViewHolder)。

而缓存到RecycledViewPool中的ViewHolder会被清理状态和位置信息，因此从RecycledViewPool查找到ViewHolder，需要重新调用bindViewHolder绑定数据。

#### 2.4.5  你是从哪些方面优化RecyclerView的？

我总结了几点，主要可以从以下几个方面对RecyclerView进行优化：

> 尽量将复杂的数据处理操作放到异步中完成。RecyclerView需要展示的数据经常是从远端服务器上请求获取，但是在网络请求拿到数据之后，需要将数据做扁平化操作，尽量将最优质的数据格式返回给UI线程。
>
> 优化RecyclerView的布局，避免将其与ConstraintLayout使用
>
> 针对快速滑动事件，可以使用addOnScrollListener添加对快速滑动的监听，当用户快速滑动时，停止加载数据操作。
>
> 如果ItemView的高度固定，可以使用setHasFixSize(true)。这样RecyclerView在onMeasure阶段可以直接计算出高度，不需要多次计算子ItemView的高度，这种情况对于垂直RecyclerView中嵌套横向RecyclerView效果非常显著。
>
> 当UI是Tab feed流时，可以考虑使用RecycledViewPool来实现多个RecyclerView的缓存共享。

**讲一下RecyclerView的缓存机制，滑动10个，再滑回去，会有几个执行onBindView？如何实现RecyclerView的局部更新，用过payload吗，notifyItemChange方法中的参数？**

- 一级缓存：从 Scrap(mAttachedScrap 和 mChangedScrap，不需要更新或在局部更新方法里传入的 payload 不为空则 ViewHolder 会加到 mAttachedScrap 中，需要更新的且未传入 payload 则会放到 mChangedScrap 中，如果是更新时，不会从 mChangedScrap 中找缓存) 或者 mCachedViews 中返回布局和内容都有效的ViewHolder，按照position或者id进行匹配，命中一级缓存无需onCreateViewHolder和onBindViewHolder；
- 二级缓存：从 ViewCacheExtension 缓存中取，也就是用户自定义的那部分缓存；
- 三级缓存：返回布局有效，内容无效的ViewHolder。在 RecycledViewPool 中获取，这里是通过 ViewType 来查找 ViewHolder 的，如果 ViewType 匹配就会返回 ViewHolder，这个时候会再次执行 onBindViewHolder() 方法；
- 如果上面的缓存中都没有则新建 ViewHolder, 会执行 createViewHolder 方法。

一个 RecyclerView 的 item 往往由许多控件组成，当需要更新 item 中的某个状态时，如果调用 notifyItemChanged(int position) 则 item 中的每个控件都需要重新布局显示，无形中加大了内存和性能的损耗。其实就是使用了一个与之前不一样的 ViewHolder 对象。最常见的坑就是点击 item 的一个按钮，却引起同 item 的 ImageView 图片闪烁一下，可以使用 payload 参数(用来传递状态等)解决这个问题，此时更新时会复用之前的 ViewHolder 对象。

而如果需要更新整个 item 则可以不传 payload 参数。另外，多次调用 notifyItemChange() 方法，不会刷新多次，而是会合并。

**RecyclerView图片错乱——给每个item中的图片设置tag**

给图片设置tag（下文中的tag设置为了图片的url），当该图片没有tag的时候说明这里还没有开始复用，那么直接加载网络图片即可；当该图片有tag的时候并且tag和图片的url相同，说明是复用来的并且图片的url还是对的，那么这个图片直接加载即可；当图片的tag和图片url不同时，说明这个图片是复用来的，所以就需要把原来的图片先设置为占位符，然后加载网络图片。

### 2.5 AsyncTask 原理

```java
public abstract class AsyncTask<Params, Progress, Result> {
    private static final int CPU_COUNT = Runtime.getRuntime().availableProcessors();
    private static final int CORE_POOL_SIZE = Math.max(2, Math.min(CPU_COUNT - 1, 4));
    private static final int MAXIMUM_POOL_SIZE = CPU_COUNT * 2 + 1;
    private static final int KEEP_ALIVE_SECONDS = 30;

    private static final ThreadFactory sThreadFactory = new ThreadFactory() {
        private final AtomicInteger mCount = new AtomicInteger(1);
        public Thread newThread(Runnable r) {
            return new Thread(r, "AsyncTask #" + mCount.getAndIncrement());
        }
    };
    private static final BlockingQueue<Runnable> sPoolWorkQueue =
        new LinkedBlockingQueue<Runnable>(128);
        
    public static final Executor THREAD_POOL_EXECUTOR;

    static {
        ThreadPoolExecutor threadPoolExecutor = new ThreadPoolExecutor(
                CORE_POOL_SIZE, MAXIMUM_POOL_SIZE, KEEP_ALIVE_SECONDS, TimeUnit.SECONDS,
                sPoolWorkQueue, sThreadFactory);
        threadPoolExecutor.allowCoreThreadTimeOut(true);
        THREAD_POOL_EXECUTOR = threadPoolExecutor;
    }

    public static final Executor SERIAL_EXECUTOR = new SerialExecutor();
    private static volatile Executor sDefaultExecutor = SERIAL_EXECUTOR;
    private final WorkerRunnable<Params, Result> mWorker;
    private final FutureTask<Result> mFuture;
    private final Handler mHandler;
    private static class SerialExecutor implements Executor {
        final ArrayDeque<Runnable> mTasks = new ArrayDeque<Runnable>();
        Runnable mActive;
        
        public synchronized void execute(final Runnable r) {
            mTasks.offer(new Runnable() {
                public void run() {
                    try {
                        r.run();
                    } finally {
                        scheduleNext();
                    }
                }
            });
            if (mActive == null) {
                scheduleNext();
            }
        }

        protected synchronized void scheduleNext() {
            if ((mActive = mTasks.poll()) != null) {
                THREAD_POOL_EXECUTOR.execute(mActive);
            }
        }
    }
    
    public AsyncTask() {
        this((Looper) null);
    }    

    public AsyncTask(@Nullable Handler handler) {
        this(handler != null ? handler.getLooper() : null);
    }

    public AsyncTask(@Nullable Looper callbackLooper) {
        mHandler = callbackLooper == null || callbackLooper == Looper.getMainLooper()
            ? getMainHandler()
            : new Handler(callbackLooper);

        mWorker = new WorkerRunnable<Params, Result>() {
            public Result call() throws Exception {
                mTaskInvoked.set(true);
                Result result = null;
                try {
                    Process.setThreadPriority(Process.THREAD_PRIORITY_BACKGROUND);
                    //noinspection unchecked
                    result = doInBackground(mParams);
                    Binder.flushPendingCommands();
                } catch (Throwable tr) {
                    mCancelled.set(true);
                    throw tr;
                } finally {
                    postResult(result);
                }
                return result;
            }
        };

        mFuture = new FutureTask<Result>(mWorker) {
            @Override
            protected void done() {
                try {
                    postResultIfNotInvoked(get());
                } catch (InterruptedException e) {
                    android.util.Log.w(LOG_TAG, e);
                } catch (ExecutionException e) {
                    throw new RuntimeException("An error occurred while executing doInBackground()",
                            e.getCause());
                } catch (CancellationException e) {
                    postResultIfNotInvoked(null);
                }
            }
        };
    }

    public static void execute(Runnable runnable) {
        sDefaultExecutor.execute(runnable);
    }
    public final AsyncTask<Params, Progress, Result> execute(Params... params) {
        return executeOnExecutor(sDefaultExecutor, params);
    }
    public final AsyncTask<Params, Progress, Result> executeOnExecutor(Executor exec,
            Params... params) {
        if (mStatus != Status.PENDING) {
            switch (mStatus) {
                case RUNNING:
                    throw new IllegalStateException("Cannot execute task:"
                            + " the task is already running.");
                case FINISHED:
                    throw new IllegalStateException("Cannot execute task:"
                            + " the task has already been executed "
                            + "(a task can be executed only once)");
            }
        }

        mStatus = Status.RUNNING;
        onPreExecute();
        mWorker.mParams = params;
        exec.execute(mFuture);
        return this;
    }
}
```

若AsyncTask被声明为Activity的非静态内部类，当Activity需销毁时，会因AsyncTask保留对Activity的引用 而导致Activity无法被回收，最终引起内存泄露
使用建议:AsyncTask应被声明为Activity的静态内部类

### 2.6 Android 常见问题 

2、Service生命周期？
service 启动方式有两种，一种是通过startService()方式进行启动，另一种是通过bindService()方式进行启动。不同的启动方式他们的生命周期是不一样.

 - 通过startService()这种方式启动的service，生命周期是这样：调用startService() --> onCreate()--> onStartConmon()--> onDestroy()。这种方式启动的话，需要注意一下几个问题，第一：当我们通过startService被调用以后，多次在调用startService(),onCreate()方法也只会被调用一次，而onStartConmon()会被多次调用当我们调用stopService()的时候，onDestroy()就会被调用，从而销毁服务。第二：当我们通过startService启动时候，通过intent传值，在onStartConmon()方法中获取值的时候，一定要先判断intent是否为null
 - 通过bindService()方式进行绑定，这种方式绑定service，生命周期走法：bindService-->onCreate()-->onBind()-->unBind()-->onDestroy()  bindservice 这种方式进行启动service好处是更加便利activity中操作service，比如加入service中有几个方法，a,b ，如果要在activity中调用，在需要在activity获取ServiceConnection对象，通过ServiceConnection来获取service中内部类的类对象，然后通过这个类对象就可以调用类中的方法，当然这个类需要继承Binder对象

3. java虚拟机和Dalvik虚拟机的区别

Java虚拟机：
1、java虚拟机基于栈。 基于栈的机器必须使用指令来载入和操作栈上数据，所需指令更多更多。
2、java虚拟机运行的是java字节码。（java类会被编译成一个或多个字节码.class文件）

Dalvik虚拟机：
1、dalvik虚拟机是基于寄存器的
2、Dalvik运行的是自定义的.dex字节码格式。（java类被编译成.class文件后，会通过一个dx工具将所有的.class文件转换成一个.dex文件，然后dalvik虚拟机会从其中读取指令和数据
3、常量池已被修改为只使用32位的索引，以简化解释器。
4、一个应用，一个虚拟机实例，一个进程（所有android应用的线程都是对应一个linux线程，都运行在自己的沙盒中，不同的应用在不同的进程中运行。每个android dalvik应用程序都被赋予了一个独立的linux PID(app_*)）

**问题： Android动态更新APP图标**

https://www.jianshu.com/p/5852ec1a6037


### 2.7 动画

**Matrix：**

 -  通过setRotate、postRtate、preRotate对图像进行旋转。
 -  通过setScale、postScale、preScale对图像进行缩放。

**BitmapShader**
BitmapShader 主要的作用就是 通过 Paint 对象，对 画布进行指定的 Bitmap 填充 ，实现一系列效果，可以有以下三种模式进行选择

- CLAMP - 拉伸，这里拉伸的是图片的最后一个元素，不断地重复，这个效果，在图片比较小，而所要画的面积比较大的时候会比较明显。
- REPEAT - 重复，横向纵向不断地重复，不同于上一模式，这种模式在图片比较小不能满足要求是，会在横向纵向不断重复绘制图形。
- MIRROR - 翻转，这种模式和 REPEAT 是类似的，只不过这里的重复是翻转着重复，和折纸的效果差不多。

```java
mSrcBitmap = Bitmap.createScaledBitmap(mBitmap, mWidth, mHeight, false);
mShader = new BitmapShader(mSrcBitmap, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP);
mPaint = new Paint();
mPaint.setShader(mShader);
mRadius = (mWidth - mBorderWidth * 2 - 4) / 2;
mCircleX = (mWidth) / 2;
mCircleY = (mHeight) / 2;
canvas.drawCircle(mCircleX, mCircleY, mRadius, mPaint);
```

**clipPath**: 图像裁剪

```java
path.addRoundRect(new RectF(0,0,w,h),rids,Path.Direction.CW); 
canvas.clipPath(path);  
```

**PorterDuff** 来实现圆型图片： 这里我们使用其中的**DST_IN**模式。整个过程就是先绘制目标图像，也就是图片；再绘制原图像，即一个圆角矩形或者圆形，这样最终目标图像只显示和原图像重合的区域。

```java
xfermode = new PorterDuffXfermode(PorterDuff.Mode.DST_IN);        
// 使用离屏缓存，新建一个srcRectF区域大小的图层
canvas.saveLayer(srcRectF, null, Canvas.ALL_SAVE_FLAG);
// ImageView自身的绘制流程，即绘制图片
super.onDraw(canvas);
// 给path添加一个圆角矩形或者圆形
if (isCircle) {
    path.addCircle(width / 2.0f, height / 2.0f, radius, Path.Direction.CCW);
} else {
    path.addRoundRect(srcRectF, srcRadii, Path.Direction.CCW);
}
paint.setAntiAlias(true);
// 画笔为填充模式
paint.setStyle(Paint.Style.FILL);
// 设置混合模式
paint.setXfermode(xfermode);
// 绘制path
canvas.drawPath(path, paint);
// 清除Xfermode
paint.setXfermode(null);
// 恢复画布状态
canvas.restore();
```

android中我们经常用到inflate方法，今天对这个方法进行一个总结，inflate方法调用方式如下：

> View.inflate(Context context, @LayoutRes int resource, ViewGroup root);
> LayoutInflater.from(Context context).inflate(@LayoutRes int resource, ViewGroup root, boolean attachToRoot);
> 说白了，一种是通过View类调用其静态方法inflate。另一种是获取LayoutInflater对象，调用LayoutInflater类的inflate方法。
- 如果root为null，无论attachToRoot为true或者false，效果都是一样的
- 如果root不为null，attachToRoot为true，表示将layout布局添加到root布局中
- 如果root不为null，attachToRoot为false，表示不将layout布局添加到root布局，若要添加则需要手动addView
- 如果root不为null，不设置attachToRoot(即调用两个参数的方法)，情况和(2)中一样

## 三、性能优化

### 3.1 布局优化

AsyncLayoutInflater:AsyncLayoutInflater是google提供的方案，让LayoutInflater.inflater过程通过子线程来做：

```java

```



性能标准就是保证60fps这个值，也就代表每一帧，只有16ms的时间来处理任务. Android系统每一次的渲染都是通过底层一个VSYNC信号来触发UI的渲染，间隔时间为16ms。我们在使用app的时候，又时候会出现界面卡顿的情况，是这个界面UI的处理超过了16ms,则会占用下一个16ms,这样就导致16ms * 2 都是显示的同一帧，也就是我看到的“卡了”。

**优化方法**

 - <include>：常用于将布局中的公共部分提取出来供其他layout共用，以实现布局模块化，这在布局编写方便提供了大大的便利。
 - <viewstub>：viewstub标签同include标签一样可以用来引入一个外部布局，不同的是，viewstub引入的布局默认不会扩张，即既不会占用显示也不会占用位置，从而在解析layout时节省cpu和内存。
 - <merge>：在使用了include后可能导致布局嵌套过多，多余不必要的layout节点，从而导致解析变慢，不必要的节点和嵌套可通过hierarchy viewer(下面布局调优工具中有具体介绍)或设置->开发者选项->显示布局边界查看。
 - 推荐FrameLayout > LinearLayout > RelativeLayout(为了优化布局，RelativeLayout会调用childrenView 的onMeasure()两次
 - 布局中既可以使用LinearLayout 也可以使用RelativeLayout，那么就尽量使用LinearLayout 。因为RelativeLayout功能比较复杂，绘制的时候占用更多的CPU时间。
 - 布局中尽量使用性能比较的ViewGroup，如：LinearLayout 、FrameLayout
 - 如果单独的一个LinearLayout 或者FrameLayout无法实现的时候，就使用RelativeLayout，尽量不要嵌套，这样反而增加了层级。
 - 不合理的xml布局对绘制的影响：一个界面要显示出来，第一步会进行解析布局，在 requestLayout 之后还要进行一系列的 measure 、 layout 、 draw 操作，若布局文件嵌套过深、拥有的标签属性过于臃肿，每一步的执行时间都会受到影响，而界面的显示是进行完这些操作后才会显示的，所以每一步操作的时间增长，最终显示的时间就会越长。

**优化工具**

1. GPU过渡绘制

```Java
打开调试GPU过度绘制
adb shell setprop debug.hwui.overdraw show

关闭调式GPU过度绘制
adb shell setprop debug.hwui.overdraw false
```

颜色标识: GPU过渡绘制从好到差:蓝-绿-淡红-红
 - 蓝色1x过度绘制
 - 绿色2x过度绘制
 - 淡红色3x过度绘制
 - 红色超过4x过度绘制

验收标准:
 - 控制过度绘制为2x
 - 不允许存在4x过度绘制
 - 不允许存在面积超过屏幕1/4区域的3x过度绘制（淡红色区域）

2、Hierarchy Viewer (Android Studio 3.1 或更高版本已废弃)
3、Lint tool

参考：【Android 性能优化之过渡绘制 - 理论篇】https://androidperformance.com/2014/10/20/android-performance-optimization-overdraw-1/
参考：【Android开发学习之高级UI原理分析】https://zhuanlan.zhihu.com/p/268943764

### 3.2 屏幕适配

**重要概念**

1. 屏幕尺寸：手机对角线的物理尺寸，单位：英寸（inch），1英寸=2.54cm
2. 屏幕分辨率：手机在横向、纵向上的像素点数总和。例如分辨率1080x1920，即宽度方向上有1080个像素点，在高度方向上有1920个像素点。单位：px（pixel），1px=1像素点
3. 屏幕像素密度： 每英寸的像素点数，单位：dpi
4. 密度无关像素：density-independent pixel，叫dp或dip，与终端上的实际物理像素点无关。单位：dp，可以保证在不同屏幕像素密度的设备上显示相同的效果
5. 独立比例像素：scale-independent pixel，叫sp或sip，Android开发时用此单位设置文字大小，可根据字体大小首选项进行缩放

**dp与px的转换**
 因为ui设计师给你的设计图是以px为单位的，Android开发则是使用dp作为单位的，那么我们需要进行转换：

| 密度类型             | 代表的分辨率（px） | 屏幕密度（dpi） | 换算（px/dp） | 比例 |
| -------------------- | ------------------ | --------------- | ------------- | ---- |
| 低密度（ldpi）       | 240x320            | 120             | 1dp=0.75px    | 3    |
| 中密度（mdpi）       | 320x480            | 160             | 1dp=1px       | 4    |
| 高密度（hdpi）       | 480x800            | 240             | 1dp=1.5px     | 6    |
| 超高密度（xhdpi）    | 720x1280           | 320             | 1dp=2px       | 8    |
| 超超高密度（xxhdpi） | 1080x1920          | 480             | 1dp=3px       | 12   |

在Android中，规定以160dpi（即屏幕分辨率为320x480）为基准：1dp=1px

```Java
android中的dp在渲染前会将dp转为px，计算公式：
px = density * dp;
density = dpi / 160;
px = dp * (dpi / 160);
```

**优化方法**
1. 使用相对布局，杜绝使用绝对布局
2. 使用9-patch图片
3. 修改系统的density。 https://segmentfault.com/a/1190000019089019
实战：https://blog.csdn.net/zb987570437/article/details/101316285

```java
// 将机器的真实像素值和目标机器的像素值进行等比缩放，就可以再不同的机器上得到看似相同的效果
public class DensityUtil {
    private static final float WIDTH = 320;//参考设备的宽，单位是dp 320 / 2 = 160

    private static float appDensity;//表示屏幕密度
    private static float appScaleDensity; //字体缩放比例，默认appDensity
 
    public static void setDensity(final Application application, Activity activity){
        //获取当前app的屏幕显示信息
        DisplayMetrics displayMetrics = application.getResources().getDisplayMetrics();
        if (appDensity == 0){
            //初始化赋值操作
            appDensity = displayMetrics.density;
            appScaleDensity = displayMetrics.scaledDensity;
 
            //添加字体变化监听回调
            application.registerComponentCallbacks(new ComponentCallbacks() {
                @Override
                public void onConfigurationChanged(Configuration newConfig) {
                    //字体发生更改，重新对scaleDensity进行赋值
                    if (newConfig != null && newConfig.fontScale > 0){
                        appScaleDensity = application.getResources().getDisplayMetrics().scaledDensity;
                    }
                }
 
                @Override
                public void onLowMemory() {
 
                }
            });
        }
        //计算目标值density, scaleDensity, densityDpi
        // 【重要：核心代码】
        float targetDensity = displayMetrics.widthPixels / 360; // 1080 / 360 = 3.0
        float targetScaleDensity = targetDensity * (appScaleDensity / appDensity);
        int targetDensityDpi = (int) (targetDensity * 160);
 
        //替换Activity的density, scaleDensity, densityDpi
        DisplayMetrics dm = activity.getResources().getDisplayMetrics();
        dm.density = targetDensity;
        dm.scaledDensity = targetScaleDensity;
        dm.densityDpi = targetDensityDpi;
    }
}

//使用也十分简单，只需要在BaseActivity的onCreate方法中调用setDensity方法即可，注意的是应该在setContentView之前设置。
public class BaseActivity extends AppCompatActivity {
    @Override
    protected void onCreate(@Nullable Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        DensityUtil.setDensity(getApplication(),this);
    }
}
```

### 3.3 包体积优化

 - Lint移除无用资源：去除不必要资源：在编译的时候，我们可能会有很多资源并没有用到，此时就可以通过shrinkResources来优化我们的资源文件，除去那些不必要的资源。
 - Prograd ：压缩，优化，混淆（资源id、代码）
 - dex优化（D8、redex）：ReDex 是 Facebook 开发的一个 Android 字节码的优化工具。它提供了 .dex 文件的读写和分析框架，并提供一组优化策略来提升字节码。
 - 资源优化：图片压缩Tinpny、WebP、PNG压缩，把图片转成webp格式：WebP是一种图片文件格式，它提供了像JPEG一样的有损压缩和像PNG一样的透明支持，但是同时它的压缩质量比JPEG或者PNG任何一个都更好，减小Image文件的大小，而不用在构建时做压缩，因此它能提高构建速度，尤其是你的APP使用了大量的图片资源。用Android Studio 可以很方便的转WebP格式，详情请看convert your images to WebP. 但是Android Studio自带的工具只能一张一张转，如果需要批量转的话，推荐一款很好的工具 WebPconv。转化成webp的话，同时也可以减少png图片压缩带来的编译速度缓慢的问题。
 - 动态库优化：去除无需兼容的ndk包：在我们项目中，有时候需要引入一些第三方或者自己开发的ndk包，但是有可能部分型号我们并不需要兼容，无需把所有的包都加载进来，这时候就可以在

gradle里面配置需要用到的包：
```Java
defaultConfig {
    ndk {
        abiFilters "armeabi-v7a","arm64-v8a"//一般只需要这两个，视具体项目而定
   }
}
```

参考【Andriod APK体积优化】https://zhuanlan.zhihu.com/p/96787772

### 3.4 编译优化

 - Gradle文件优化，重复的Gradle脚本放到一个脚本文件，通过apply from: file引入
 - org.gradle.parallel=true、org.gradle.daemon=true

>1.开启编译守护进程：该进程在第一次启动后回一直存在，当你进行二次编译的时候，可以重用该进程。同样是在gradle.properties中设置。
>2.开启并行编译：在项目根目录下面的gradle.properties中设置，开启并行编译，默认情况下Gradle处理多模块时，往往是挨个按顺序处理

 - 分多module管理：抽取代码中相对独立的功能模块，创建新的module来开发，通过这种方式模块化你的代码将允许构建系统仅仅只编译那些有改动的模块，并将其构建结果缓存下来以被后面的构建使用。同时也可以提高开发效率，发布到maven上多APP公用。

 - 加大可编译内存：Dex-in-process 允许多个DEX 进程运行在一个单独的VM 中,这使得增量构建和清理构建变得更快。需要设置至少1536MB 的堆大小内存。如果在你的内层build.gradle 文件中为android.dexOptions.javaMaxHeapSize定义了一个值，那么你需要给Gradle的堆大小设置 的值为比javaMaxHeapSize多512MB，并且满足至少为1536MB。同样是在gradle.properties中设置。

> //Gradle 后台程序的最大堆大小
> org.gradle.jvmargs=-Xmx2048m

 - ZipAlign优化：在应用程序上运行zipalign，使得在运行时Android与应用程序间的交互更加有效率。让应用程序和整个系统运行得更快。在app下面的build.gradle文件中设置：
```Java
buildTypes {
        debug {
            zipAlignEnabled true
        }
        release{
            zipAlignEnabled true
        }
}
```

 - 配置 dexOptions 和 开启 library pre-dexing（dex预处理）：Dex-in-process:新发布的Android Studio 2.1增加了一个新的特性：Dex In Process，可以极大的加快重新编译的速度，同样也能提高Instant Run的性能。配置相应的DEX构建特性可以提高构建速度。
```Java
dexOptions {
        javaMaxHeapSize "2048m"
        // 忽略方法数限制的检查
        jumboMode true
        // 是否对依赖的库进行dex 预处理来使你的增量构建更快速，
        // 因为这个特性可能会使你的clean 构建变慢，
        // 因此在你的持续集成服务器上你可能想关闭这个特性
        preDexLibraries true
        //设置最大的线程数量使用当运行 dex-in-process时,默认值是4，如果不确定，还是用默认值吧
        maxProcessCount 8
    }
```
>（1）preDexLibraaies : 声明是否对依赖的库进行dex 预处理来使你的增量构建更快速，因为这个特性可能会使你的clean 构建变慢，因此在你的持续集成服务器上你可能想关闭这个特性。
>（2）javaMaxHeapSize: 为DEX 编译器 设置最大的堆大小，相对于设置这个属性，你应该增加 Gradle的 堆大小（这个堆大小dex-in-process可用的时候对DEX 编译器有效）这个值的设置需要调整第3点优化的值。
>（3）maxProcessCount : 设置最大的线程数量使用当运行 dex-in-process时,默认值是4。
注：这里的参数值没有一个规定的值，需要调整数值来测试一下哪个更适合，不然会得到一个负面的影响。

### 3.5 内存优化

![](https://i0.hdslb.com/bfs/article/0a30c43739ef67917dba6f853aaff2d2a41e9dd6.png@1320w_622h.webp)

常见内存泄漏：

- 单例造成的内存泄漏
- 非静态内部类
- Handler造成内存泄漏
- 线程造成内存泄漏
- WebView造成内存泄漏 ----> 单进程
- 属性动画导致的内存泄露
- 数据库操作、文件close
- 广播注册与解注册、观察者注册与解注册

内存抖动：频繁的分配与回收内存，下面是避免发生内存抖动的几点建议：

- 尽量避免在循环体内创建对象，应该把对象创建移到循环体外。
- 注意自定义View的onDraw()方法会被频繁调用，所以在这里面不应该频繁的创建对象。
- 当需要大量使用Bitmap的时候，试着把它们缓存在数组中实现复用。
- 对于能够复用的对象，同理可以使用对象池将它们缓存起来。

https://www.bilibili.com/read/cv9190450?from=articleDetail&spm_id_from=333.341.b_726561645265636f6d6d656e64496e666f.1

### 3.6 网络优化

1. 连接池复用
2. 长连接
3. 请求头gzip压缩
4. NDS缓存

### 3.7 卡顿优化

BlockCanary检测：Looper.print(">>>") 、postFrameCallBack()

```
public class FPSFrameCallback implements Choreographer.FrameCallback {
   private static final String TAG = "FPS_TEST";
    private long mLastFrameTimeNanos = 0;
    private long mFrameIntervalNanos;
    public FPSFrameCallback(long lastFrameTimeNanos) {
        mLastFrameTimeNanos = lastFrameTimeNanos;
        mFrameIntervalNanos = (long)(1000000000 / 60.0);
    }
    @Override
    public void doFrame(long frameTimeNanos) {
        //初始化时间
        if (mLastFrameTimeNanos == 0) {
            mLastFrameTimeNanos = frameTimeNanos;
        }
        final long jitterNanos = frameTimeNanos - mLastFrameTimeNanos;
        if (jitterNanos >= mFrameIntervalNanos) {
            final long skippedFrames = jitterNanos / mFrameIntervalNanos;
            if(skippedFrames>30){
                Log.i(TAG, "Skipped " + skippedFrames + " frames!  "
                        + "The application may be doing too much work on its main thread.");
            }
        }
        mLastFrameTimeNanos=frameTimeNanos;
        //注册下一帧回调
        Choreographer.getInstance().postFrameCallback(this);
    }
}

```



### 3.8 启动优化

**基本操作**

1. 将启动页主题背景设置成闪屏页图片
这么做的目的主要是为了消除启动时的黑白屏，给用户一种秒响应的感觉，但是并不会真正减少用户启动时间，仅属于视觉优化。

1. 主页面布局优化
   - 通过减少冗余或者嵌套布局来降低视图层次结构
   - 用 ViewStub 替代在启动过程中不需要显示的 UI 控件

1. Application 和 主 Activity 的 onCreate 中异步初始化某些代码

   因为在主线程上进行资源初始化会降低启动速度，所以可以将不必要的资源初始化延迟，达到优化的效果。但是这里要注意懒加载集中化的问题，别用户启动时间快了，但是无法在界面上操作就尴尬了。

**高级**

1. 通过 redex 重排列 class 文件
2. systrace 查找耗时代码

参考：【面试官：今日头条启动很快，你觉得可能是做了哪些优化？】https://www.jianshu.com/p/79f1ffda1a03

### 3.9 存储优化

**1. SharedPreferences 原理**

```java
public interface SharedPreferences {
    public interface Editor {
        Editor putString(String key, @Nullable String value);
        boolean commit(); // 同步
        void apply();     // 异步
    }
}

final class SharedPreferencesImpl implements SharedPreferences {
    private Map<String, Object> mMap;
    SharedPreferencesImpl(File file, int mode) {
        startLoadFromDisk();
    }
    
    private void startLoadFromDisk() {
        synchronized (mLock) {
            mLoaded = false;
        }
        new Thread("SharedPreferencesImpl-load") {
            public void run() {
                loadFromDisk();
            }
        }.start();
    }    
    private void loadFromDisk() {
        synchronized (mLock) {
            if (mLoaded) {
                return;
            }
			Map<String, Object> map = null;
            map = (Map<String, Object>) XmlUtils.readMapXml(str);
        } 
    }
}
```

1、找到对应name的文件
2、加载对应文件到内存中SharedPreference
3、一个xml文件对应一个SharedPreferences单例

**1.1 commit()流程**

```java
public boolean commit() {
 	  MemoryCommitResult mcr = commitToMemory();
    SharedPreferencesImpl.this.enqueueDiskWrite(mcr, null);
    mcr.writtenToDiskLatch.await();
    notifyListeners(mcr);
    return mcr.writeToDiskResult;
}
```

1、首先将编辑的结果同步到内存中。

2、enqueueDiskWrite（）将这个结果同步到磁盘中，enqueueDiskWrite()的第二个参数postWriteRunnable传入空。通常情况下也就是mDiskWritesInFlight（正在执行的写入磁盘操作的数量）为1的时候，直接在当前所在线程执行写入磁盘操作。否则还是异步到QueuedWork中去执行。commit()时，写入磁盘操作会发生在当前线程的说法是不准确的。

3、执行mcr.writtenToDiskLatch.await(); MemoryCommitResult 中有个一个CountDownLatch 成员变量，他的具体作用可以查阅其他资料。总的来说，当前线程执行会堵塞在这，直到mcr.writtenToDiskLatch满足了条件。也就是当写入磁盘成功之后，会继续执行下面的操作。

4、所以，commit提交之后会有返回结果，同步堵塞直到有返回结果。

**1.2 apply()流程 **

```java
public void apply() {
    final long startTime = System.currentTimeMillis();
    final MemoryCommitResult mcr = commitToMemory();
    final Runnable awaitCommit = new Runnable() {
          @Override
          public void run() {     
            mcr.writtenToDiskLatch.await();
    }
    // 加入到QueuedWork中，是一个单线程的操作。
    QueuedWork.addFinisher(awaitCommit);
    Runnable postWriteRunnable = new Runnable() {
         @Override
         public void run() {
                awaitCommit.run();
                QueuedWork.removeFinisher(awaitCommit);
          }
    }
    SharedPreferencesImpl.this.enqueueDiskWrite(mcr, postWriteRunnable);
    notifyListeners(mcr);  
}
```

**1.3 QueuedWork**

```java
private static final long DELAY = 100;
public static void queue(Runnable work, boolean shouldDelay) {
    Handler handler = getHandler();
    synchronized (sLock) {
        sWork.add(work);
        if (shouldDelay && sCanDelay) {
            handler.sendEmptyMessageDelayed(QueuedWorkHandler.MSG_RUN, DELAY);
        } else {
            handler.sendEmptyMessage(QueuedWorkHandler.MSG_RUN);
        }
    }
}
// 当apply()方式提交的时候，默认消息会延迟发送100毫秒，避免频繁的磁盘写入操作。
// 当commit()方式，调用QueuedWork的queue()时，会立即向handler()发送Message。
```

![](https://img-blog.csdnimg.cn/20200729085627939.png?x-oss-process=image/watermark,type_ZmFuZ3poZW5naGVpdGk,shadow_10,text_aHR0cHM6Ly9ibG9nLmNzZG4ubmV0L3UwMTM3NTAyNDQ=,size_16,color_FFFFFF,t_70)

Andorid 7.0及以上会抛出异常，Sharepreferences不再支持多进程模式。多进程共享文件会出现问题的本质在于，因为不同进程，所以线程同步会失效。要解决这个问题，可尝试跨进程解决方案，如ContentProvider、AIDL、Service。

>1、commit()方法和apply()方法的区别：commit()方法是同步的有返回结果，同步保证使用Countdownlatch，即使同步但不保证往磁盘的写入是发生在当前线程的。apply()方法是异步的具体发生在QueuedWork中，里面维护了一个单线程去执行磁盘写入操作。

>2、commit()和apply()方法其实都是Block主线程。commit()只要在主线程调用就会堵塞主线程; apply（）方法磁盘写入操作虽然是异步的，但是当组件(Activity Service BroadCastReceiver)这些系统组件特定状态转换的时候，会把QueuedWork中未完成的那些磁盘写入操作放在主线程执行，且如果比较耗时会产生ANR，手动可怕。

>3、跨进程操作，需要借助Android平台常规的IPC手段（如，AIDL ContentProvider等）来完成。

参考：【SharedPreferences ANR问题分析和解决 & Android 8.0的优化】https://www.jianshu.com/p/3f64caa567e5?utm_source=desktop

### 3.10 进程保活

1. Android 进程优先级： 前台进程、可见进程、服务进程、后台进程、空进程
2. Android  进程回收策略：Low memoey killer: 通过复杂的评分机制对进程打分，然后将分数高的进程判定为bad进程
3. oom_adj： 进程优先级，值越小，优先级越高，越不容易被Kill
4. 保活方案：
   - 相互唤醒的意思就是，假如你手机里装了支付宝、淘宝、天猫、UC等阿里系的app，那么你打开任意一个阿里系的app后，有可能就顺便把其他阿里系的app给唤醒了。这个完全有可能的。此外，开机，网络切换、拍照、拍视频时候，利用系统产生的广播也能唤醒app，不过Android N已经将这三种广播取消了。
   - 让service.onStartCommand返回START_STICKY，START_STICKY是service被kill掉后自动重启保活100%
   - 锁屏的时候，拉起一个像素点的Activity，解锁的时候，关闭这个Activity
   - 前台服务


## 四、开源框架源码分析

### 4.1 OkHttp

HTTP是现代应用常用的一种交换数据和媒体的网络方式，高效地使用HTTP能让资源加载更快，节省带宽。OkHttp是一个高效的HTTP客户端，它有以下默认特性：

- 支持HTTP/2，允许所有同一个主机地址的请求共享同一个socket连接
- 连接池减少请求延时
- 透明的GZIP压缩减少响应数据的大小
- 缓存响应内容，避免一些完全重复的请求

当网络出现问题的时候OkHttp依然坚守自己的职责，它会自动恢复一般的连接问题，如果你的服务有多个IP地址，当第一个IP请求失败时，OkHttp会交替尝试你配置的其他IP，OkHttp使用现代TLS技术(SNI, ALPN)初始化新的连接，当握手失败时会回退到TLS 1.0。

##### 二、OkHttp 实现原理

> OkHttp 主要是通过 5 个拦截器和 3 个双端队列（2 个异步队列，1 个同步队列）工作。内部实现通过一个责任链模式完成，将网络请求的各个阶段封装到各个链条中，实现了各层的解耦。

> OkHttp 的底层是通过 Socket 发送 HTTP 请求与接受响应，但是 OkHttp 实现了连接池的概念，即对于同一主机的多个请求，可以公用一个 Socket 连接，而不是每次发送完 HTTP 请求就关闭底层的 Socket，这样就实现了连接池的概念。而 OkHttp 对 Socket 的读写操作使用的 OkIo 库进行了一层封装。

执行流程：

- 通过构建者构建出OkHttpClient对象,再通过newCall方法获得RealCall请求对象.
- 通过RealCall发起同步或异步请求,而决定是异步还是同步请求的是由线程分发器dispatcher来决定.
- 当发起同步请求时会将请求加入到同步队列中依次执行,所以会阻塞UI线程,需要开启子线程执行.
- 当发起异步请求时会创建一个线程池,并且判断请求队列是否大于最大请求队列64,请求主机数是否大于5,如果大于请求添加到异步等待队列中,否则添加到异步执行队列,并执行任务.

#### Okhttp 网络缓存如何实现？

OKHttp 默认只支持 get 请求的缓存。

- 第一次拿到响应后根据头信息决定是否缓存。
- 下次请求时判断是否存在本地缓存，是否需要使用对比缓存、封装请求头信息等等。
- 如果缓存失效或者需要对比缓存则发出网络请求，否则使用本地缓存。

#### 3.Okhttp 网络连接怎么实现复用？

HttpEngine 在发起请求之前，会先调用nextConnection()来获取一个Connection对象，如果可以从ConnectionPool中获取一个Connection对象，就不会新建，如果无法获取，就会调用createnextConnection()来新建一个Connection对象，这就是 Okhttp 多路复用的核心，不像之前的网络框架，无论有没有，都会新建Connection对象。

![image](https://img-blog.csdnimg.cn/20210312101552861.png?x-oss-process=image/watermark,type_ZmFuZ3poZW5naGVpdGk,shadow_10,text_aHR0cHM6Ly9ibG9nLmNzZG4ubmV0L3dlaXhpbl8zOTA2OTAzNA==,size_16,color_FFFFFF,t_70)

#### 4.Dispatcher 的功能是什么？

Dispatcher中文是分发器的意思，和拦截器不同的是分发器不做事件处理，只做事件流向。他负责将每一次Requst进行分发，压栈到自己的线程池，并通过调用者自己不同的方式进行异步和同步处理。 通俗的讲就是主要维护任务队列的作用。

- 记录同步任务、异步任务及等待执行的异步任务。
- 调度线程池管理异步任务。
- 发起/取消网络请求 API：execute、enqueue、cancel。

Dispatcher 类，该类中维护了三个双端队列（Deque）：

> readyAsyncCalls：准备运行的异步请求
> runningAsyncCalls：正在运行的异步请求
> runningSyncCalls：正在运行的同步请求

OkHttp 设置了默认的最大并发请求量 maxRequests = 64 和单个 Host 主机支持的最大并发量 maxRequestsPerHost = 5

#### 5.addInterceptor 与 addNetworkInterceptor 的区别？

二者通常的叫法为应用拦截器和网络拦截器，从整个责任链路来看，应用拦截器是最先执行的拦截器，也就是用户自己设置request属性后的原始请求，而网络拦截器位于ConnectInterceptor和CallServerInterceptor之间，此时网络链路已经准备好，只等待发送请求数据。

> 1、首先，应用拦截器在RetryAndFollowUpInterceptor和CacheInterceptor之前，所以一旦发生错误重试或者网络重定向，网络拦截器可能执行多次，因为相当于进行了二次请求，但是应用拦截器永远只会触发一次。另外如果在CacheInterceptor中命中了缓存就不需要走网络请求了，因此会存在短路网络拦截器的情况。
> 2、其次，如上文提到除了CallServerInterceptor，每个拦截器都应该至少调用一次realChain.proceed方法。实际上在应用拦截器这层可以多次调用proceed方法（本地异常重试）或者不调用proceed方法（中断），但是网络拦截器这层连接已经准备好，可且仅可调用一次proceed方法。
> 3、最后，从使用场景看，应用拦截器因为只会调用一次，通常用于统计客户端的网络请求发起情况；而网络拦截器一次调用代表了一定会发起一次网络通信，因此通常可用于统计网络链路上传输的数据。

#### 6、Okhttp 拦截器的作用是什么？

1、应用拦截器

拿到的是原始请求，可以添加一些自定义header、通用参数、参数加密、网关接入等等。

- RetryAndFollowUpInterceptor 处理错误重试和重定向
- BridgeInterceptor 应用层和网络层的桥接拦截器，主要工作是为请求添加cookie、添加固定的header，比如Host、Content-Length、Content-Type、User-Agent等等，然后保存响应结果的cookie，如果响应使用gzip压缩过，则还需要进行解压。
- CacheInterceptor 缓存拦截器，如果命中缓存则不会发起网络请求。
- ConnectInterceptor 连接拦截器，内部会维护一个连接池，负责连接复用、创建连接（三次握手等等）、释放连接以及创建连接上的socket流。

2、网络拦截器

用户自定义拦截器，通常用于监控网络层的数据传输。

- CallServerInterceptor 请求拦截器，在前置准备工作完成后，真正发起了网络请求。

#### 7、Okhttp 有哪些优势？

- 支持 http2，对一台机器的所有请求共享同一个 Socket
- 内置连接池，支持连接复用，减少延迟
- 支持透明的 gzip 压缩响应体
- 响应缓存可以完全避免网络重复请求
- 请求失败时自动重试主机的其他 ip，自动重定向
- 丰富的 API，可扩展性好

#### 8、response.body().string() 为什么只能调用一次？

我们可能习惯在获取到Response对象后，先response.body().string()打印一遍 Log，再进行数据解析，却发现第二次直接抛异常，其实直接跟源码进去看就发现，通过source拿到字节流以后，直接调用closeQuietly（）方法关闭了，这样第二次再去通过source读取就直接流已关闭的异常了

源码分析：1.  Android网络编程（五）-由Okhttp看网络库： https://www.jianshu.com/p/499874ddf3fa

### 4.2 Glide

参考一：【整个流程】Glide源码分析 ： https://juejin.cn/post/6844904009384329230
参考二：【三级缓存】Glide 系列-3：Glide 缓存的实现原理（4.8.0）： https://juejin.cn/post/6844903757671579656#heading-4

### 4.3 LeakCanary

<img src="https://upload-images.jianshu.io/upload_images/4768590-f80b3659990ac86d.png?imageMogr2/auto-orient/strip|imageView2/2/w/649/format/webp" style="zoom:150%;" />

1. AppWatcherInstaller : ContentProvider() 利用Android 系统启动的时候，首先会启动ContentProvider，自动调用onCreate方法

```kotlin
//[InternalAppWatcher.kt]
internal object InternalAppWatcher {
  // 首先进入这里
  fun install(application: Application) {
    InternalAppWatcher.application = application
    val configProvider = { AppWatcher.config }
    ActivityDestroyWatcher.install(application, objectWatcher, configProvider)
    FragmentDestroyWatcher.install(application, objectWatcher, configProvider)
    onAppWatcherInstalled(application)
  }
}
```

 - 1.Activity：通过在Application中注册registerActivityLifecycleCallbacks绑定Activity生命周期回调，并在onActivityDestroyed回调中监控Activity
 - 2.Fragment：通过在Application中注册registerActivityLifecycleCallbacks绑定Activity生命周期回调，并在onActivityCreated回调中，通过在Activity中注册注册FragmentLifecycleCallbacks回调，并在onFragmentDestroyed回调时，监控fragment
 - 3.Fragment View：通过在Application中注册registerActivityLifecycleCallbacks绑定Activity生命周期回调，并在onActivityCreated回调中，通过在Activity中注册注册FragmentLifecycleCallbacks回调，并在onFragmentViewDestroyed回调中监控Fragment View

**2. ObjectWatcher**

```kotlin
class ObjectWatcher constructor(
  private val clock: Clock,
  private val checkRetainedExecutor: Executor,
  private val isEnabled: () -> Boolean = { true }
) {
  private val watchedObjects = mutableMapOf<String, KeyedWeakReference>()
  private val queue = ReferenceQueue<Any>()
  
  @Synchronized fun watch(
    watchedObject: Any,
    name: String
  ) {
    removeWeaklyReachableObjects()
    val key = UUID.randomUUID().toString()
    val watchUptimeMillis = clock.uptimeMillis()
    val reference = KeyedWeakReference(watchedObject, key, name, watchUptimeMillis, queue)
    watchedObjects[key] = reference
    checkRetainedExecutor.execute {
      	// 延迟5s执行
        moveToRetained(key)
    }
  }
  
  private fun removeWeaklyReachableObjects() {
    // 弱引用一旦变得弱可达，就会立即入队。这将在 finalization 或者 GC 之前发生。
    var ref: KeyedWeakReference?
    do {
      ref = queue.poll() as KeyedWeakReference?
      // 引用队列里面的元素都是已经回收过的，所以需要剔除出去
      if (ref != null) {
        watchedObjects.remove(ref.key)
      }
    } while (ref != null)
  }
  
  // 其实是在主线程里面执行的，Looper为mainLooper对象
  @Synchronized private fun moveToRetained(key: String) {
   	// 首次执行引用队列清除操作
    removeWeaklyReachableObjects()
    val retainedRef = watchedObjects[key]
    if (retainedRef != null) {
      // 怀疑可回收对象
      retainedRef.retainedUptimeMillis = clock.uptimeMillis()
      onObjectRetainedListeners.forEach { it.onObjectRetained() }
    }
  }  
}

// [HeapDumpTrigger]
internal class HeapDumpTrigger(
  private val application: Application,
  private val backgroundHandler: Handler,
  private val objectWatcher: ObjectWatcher,
  private val gcTrigger: GcTrigger,
  private val heapDumper: HeapDumper,
  private val configProvider: () -> Config
) {
  fun onObjectRetained() {
    scheduleRetainedObjectCheck("found new object retained")
  }
  
  private fun scheduleRetainedObjectCheck(reason: String) {
    checkScheduled = true
    backgroundHandler.post {
      checkScheduled = false
      checkRetainedObjects(reason)
    }
  }  
  
  // 转交后台线程运行
  private fun checkRetainedObjects(reason: String) {
    val config = configProvider()

    var retainedReferenceCount = objectWatcher.retainedObjectCount
    // --> 1. removeWeaklyReachableObjects()
    // --> 2. watchedObjects.count { it.value.retainedUptimeMillis != -1L }
    //
    if (retainedReferenceCount > 0) {
      gcTrigger.runGc()
      // --> 1. Runtime.getRuntime().gc()
      // --> 2. Thread.sleep(100)
      // --> 3. System.runFinalization()
      retainedReferenceCount = objectWatcher.retainedObjectCount
    }
    // 当前泄露实例个数小于 5 个，不进行 heap dump
    if (checkRetainedCount(retainedReferenceCount, config.retainedVisibleThreshold)) return
    val heapDumpFile = heapDumper.dumpHeap()
    HeapAnalyzerService.runAnalysis(application, heapDumpFile)
  }  
}
```

参考： https://www.jianshu.com/p/9d7cabfb2f8d

### 4.4 Retrofit

**1. Retrofit 成员**

```java
public final class Retrofit {
  //网络请求缓存，如：请求方法、请求头、请求体，各种适配器等
  private final Map<Method, MethodHandler> methodHandlerCache = new LinkedHashMap<>();
  //okhttp工厂，真正发送交易的处理类
  private final okhttp3.Call.Factory callFactory;
  //请求url域名
  private final BaseUrl baseUrl;
  //数据转换器工厂集
  private final List<Converter.Factory> converterFactories;
  //网络请求适配器工厂集
  private final List<CallAdapter.Factory> adapterFactories;
  //异步请求结果线程切换执行器
  private final Executor callbackExecutor;

  Retrofit(okhttp3.Call.Factory callFactory, BaseUrl baseUrl,
      List<Converter.Factory> converterFactories, List<CallAdapter.Factory> adapterFactories,
      Executor callbackExecutor, boolean validateEagerly) {
    this.callFactory = callFactory;
    this.baseUrl = baseUrl;
    this.converterFactories = converterFactories;
    this.adapterFactories = adapterFactories;
    this.callbackExecutor = callbackExecutor;
    this.validateEagerly = validateEagerly;
  }
  
  // 默认初始化动作
  public Retrofit build() {
      //创建retrofit前对baseurl进行非空判断
      if (baseUrl == null) {
        throw new IllegalStateException("Base URL required.");
      }

      okhttp3.Call.Factory callFactory = this.callFactory;
      //创建okhttpClient，并赋予callFactory成员变量
      if (callFactory == null) {
        callFactory = new OkHttpClient();
      }
	
      // 默认主线程回调
      Executor callbackExecutor = this.callbackExecutor;
      if (callbackExecutor == null) {
        callbackExecutor = platform.defaultCallbackExecutor();
      }
      
      List<CallAdapter.Factory> adapterFactories = new ArrayList<>(this.adapterFactories);
      adapterFactories.add(Platform.get().defaultCallAdapterFactory(callbackExecutor));

      List<Converter.Factory> converterFactories = new ArrayList<>(this.converterFactories);

      return new Retrofit(callFactory, baseUrl, converterFactories, adapterFactories,
          callbackExecutor, validateEagerly);
  }    
}
```

**2.create方法**

```java
public <T> T create(final Class<T> service) {
    Utils.validateServiceInterface(service);
    // 判断是否需要提前验证
    if (validateEagerly) {
      eagerlyValidateMethods(service);
    }
    // 创建了网络请求接口的动态代理对象，即通过动态代理创建网络请求接口的实例 （并最终返回）
    // 该动态代理是为了拿到网络请求接口实例上所有注解
    return (T) Proxy.newProxyInstance(service.getClassLoader(), new Class<?>[] { service },
        new InvocationHandler() {
          private final Platform platform = Platform.get();
          @Override public Object invoke(Object proxy, Method method, Object... args)
              throws Throwable {
            // Object 方法
            if (method.getDeclaringClass() == Object.class) {
              return method.invoke(this, args);
            }
            // default接口
            if (platform.isDefaultMethod(method)) {
              return platform.invokeDefaultMethod(method, service, proxy, args);
            }
            ServiceMethod<Object, Object> serviceMethod =
                (ServiceMethod<Object, Object>) loadServiceMethod(method);
            OkHttpCall<Object> okHttpCall = new OkHttpCall<>(serviceMethod, args);
            return serviceMethod.callAdapter.adapt(okHttpCall);
          }
        });
}
 
ServiceMethod<?> loadServiceMethod(Method method) {
    ServiceMethod<?> result = serviceMethodCache.get(method);
    if (result != null) return result;
		// 缓存池
    synchronized (serviceMethodCache) {
      result = serviceMethodCache.get(method);
      if (result == null) {
        // 注解处理器解析注解参数
        result = ServiceMethod.parseAnnotations(this, method);
        serviceMethodCache.put(method, result);
      }
    }
    return result;
}
 
```

**3. 进行网络请求**

```java
final class DefaultCallAdapterFactory extends CallAdapter.Factory {
  @Override public @Nullable CallAdapter<?, ?> get(
      Type returnType, Annotation[] annotations, Retrofit retrofit) {
    
      return new CallAdapter<Object, Call<?>>() {
      @Override public Type responseType() {
        return responseType;
      }

      @Override public Call<Object> adapt(Call<Object> call) {
        return executor == null
            ? call
            : new ExecutorCallbackCall<>(executor, call);
      }
    };      
  }    
}

  static final class ExecutorCallbackCall<T> implements Call<T> {
    final Executor callbackExecutor;
    final Call<T> delegate;

    ExecutorCallbackCall(Executor callbackExecutor, Call<T> delegate) {
      this.callbackExecutor = callbackExecutor;
      this.delegate = delegate;
    }

    @Override public void enqueue(final Callback<T> callback) {
      checkNotNull(callback, "callback == null");
      // OkHttpCall<T>
      delegate.enqueue(new Callback<T>() {
        @Override public void onResponse(Call<T> call, final Response<T> response) {
          callbackExecutor.execute(new Runnable() {
            @Override public void run() {
              if (delegate.isCanceled()) {
                callback.onFailure(ExecutorCallbackCall.this, new IOException("Canceled"));
              } else {
                callback.onResponse(ExecutorCallbackCall.this, response);
              }
            }
          });
        }

        @Override public void onFailure(Call<T> call, final Throwable t) {
          callbackExecutor.execute(new Runnable() {
            @Override public void run() {
              callback.onFailure(ExecutorCallbackCall.this, t);
            }
          });
        }
      });
    }
}
```

最终的网络请求其实是走OkHttpCall

```java
final class OkHttpCall<T> implements Call<T> {
  @Override public void enqueue(final Callback<T> callback) {
    okhttp3.Call call;
    synchronized (this) {
      call = rawCall;
      if (call == null && failure == null) {
        try {
          call = rawCall = createRawCall();
        } catch (Throwable t) {
        }
      }
    }

    call.enqueue(new okhttp3.Callback() {
      @Override public void onResponse(okhttp3.Call call, okhttp3.Response rawResponse) {
        Response<T> response;
        try {
          response = parseResponse(rawResponse);
        } catch (Throwable e) {
          return;
        }

        try {
          callback.onResponse(OkHttpCall.this, response);
          // -> T body = responseConverter.convert(catchingBody);
        } catch (Throwable t) {
        }
      }
    });
  }     
}
```


参考：https://www.jianshu.com/p/ea6abb68ea0e

### 4.5 ARouter

```
ARouter是阿里开源的一款android路由框架。通过路由进行界面跳转，区别于 Intent的显隐式跳转。在组件化的项目中，友好的解决了因模块互相依赖冲突，而界面互相跳转不了的问题，使用ARouter进行跳转，两个 library互相不依赖，也可以相互跳转。
```

ARouter的工作过程可以分为三个部分：

**1. 编译期通过注解处理器生成相关的中间类**

在编译期会生成几个关键的中间类：

（1）**IRouteRoot接口的实现类**：

每个moudle下都会生成一个该类型的实现类，通过module名来区分的，该类的作用是将每个module下所有的分组按照组名和对应分组的实现类(IRouteGroup接口的实现类)的Class对象做一个映射，然后保存在一个全局的groupIndex的map表中。

（2）**IInterceptorGroup接口的实现类**：该类的作用是将各个module下的自定义的interceptor 按照优先级和interceptor的Class对象做一个映射，然后保存在一个全局的interceptorIndex的map表中。

（3）**IProviderGroup接口的实现类**：该类的作用的是将项目中自定义的提供序列化功能的类的相关信息以RouteMeta类的对象保存在全局的providerIndex的map表中。

（4）**IRouteGroup接口的实现类**：该类的作用是将每个分组下所有route地址对应页面的相关信息分别封装在RouteMeta对象中，然后将route地址与对应的RouteMeta对象做一个映射保存在全局的routes map表中。

**2. 程序启动时初始化ARouter**

初始化时ARouter的init()方法首先会在app内查找指定package包目录下所有class类文件，然后在这些class中对三种类型的class进行初始化:
 - （1）是IRouter接口的实现类；
 - （2）是IInterceptorGroup接口的实现类;
 - （3）是IProviderGroup的实现类；

**3. 通过ARouter实例解析路由地址实现页面跳转及参数专递**
>在使用ARouter的时候是通过ARouter.getInstance().build("route").withString(param)...navigation().这种方式来调用的。

首先获取ARouter的一个单例调用build()方法传入路由地址，build方法会根据路由地址获取所属的组名，并把路由地址和组名等信息封装在PostCard类型(继承RouteMeta类型的)的对象中返回，navigation()方法最后会调用到ARouter的navigation()方法，这个方法中会先做一些前置的工作，主要是通过调用LogisticsCenter类的静态方法completion()来完成的，这个方法中会先通过路由地址在全局的routes表中查找对应页面信息是否存在，如果存在就继续后面的逻辑，如果不存在也就是第一次遇到该分组的路由时，会继续根据组名在全局的groupIndex表中查找对应的分组实现类的Class对象(一般情况下只要初始化成功了，这个Class对象就一定会存在的，如果不存在就会抛异常)，然后通过反射的方式创建该类的实例并调用loadInto()方法将该组下所有的路由地址与对应页面的信息做一个映射保存在全局的routes表中，再次调用completion()方法，此时路由地址对应的页面信息有了，接下来会把对应的页面信息存到pastcard对象中，然后根据postcard中存储的页面类型进行判断，这里判断了两种类型:IProvider类型和Fragment类型，如果是Provider类型 会获取该类的Class对象通过反射的方式创建一个实例并存储在postcard的provider变量中，同时将该route地址对应的Class对象与该实例做一个映射保存在全局的providers的map表中，并设置其绿色通道标志位；如果是Fragment类型则设置绿色通道标志位即可。然后返回navigation()继续执行，接下来会根据postcard中存储的类型分别进行处理：
 - （1）如果是Activity类型的话，会创建一个intent设置设置相关参数及flag位，然后通过startActivity()方式启动目标页面；
 - （2）如果是Provider类型 就直接返回postcard中provider变量；
 - （3）如果是broadcastRecevier,service,contentProvider及fragment类型时，则使用该类的Class对象通过反射的方式创建一个实例，如果该实例是v4或是app包中的fragment的话则强转为对应类型，最后返回该实例；其他类型则返回null。

参考： https://blog.csdn.net/xiaoguidan159/article/details/100548755

### 4.6 VirtualAPK

**hook Activity**

```java
public class Hooker {
    private static final String TAG = "Hooker";

    public static void hookInstrumentation() throws Exception {
        Class<?> activityThread = Class.forName("android.app.ActivityThread");
        Method sCurrentActivityThread = activityThread.getDeclaredMethod("currentActivityThread");
        sCurrentActivityThread.setAccessible(true);
        //获取ActivityThread 对象
        Object activityThreadObject = sCurrentActivityThread.invoke(activityThread);

        //获取 Instrumentation 对象
        Field mInstrumentation = activityThread.getDeclaredField("mInstrumentation");
        mInstrumentation.setAccessible(true);
        Instrumentation instrumentation = (Instrumentation) mInstrumentation.get(activityThreadObject);
        CustomInstrumentation customInstrumentation = new CustomInstrumentation(instrumentation);
        //将我们的 customInstrumentation 设置进去
        mInstrumentation.set(activityThreadObject, customInstrumentation);
    }
}
```

**hook IActivityManager**

```java
public class PluginManager {
       // Android API 26及其以上
       private void hookAMSForO() {
           try {
               Singleton<IActivityManager> defaultSingleton = (Singleton<IActivityManager>) ReflectUtil.getField(ActivityManager.class, null, "IActivityManagerSingleton");
               IActivityManager activityManagerProxy = ActivityManagerProxy.newInstance(this, defaultSingleton.get());
               ReflectUtil.setField(defaultSingleton.getClass().getSuperclass(), defaultSingleton, "mInstance", activityManagerProxy);
           } catch (Exception e) {
               e.printStackTrace();
           }
       }
       
       // Android API 26以下
       private void hookSystemServices() {
             try {
                 Singleton<IActivityManager> defaultSingleton = (Singleton<IActivityManager>) ReflectUtil.getField(ActivityManagerNative.class, null, "gDefault");
                 IActivityManager activityManagerProxy = ActivityManagerProxy.newInstance(this, defaultSingleton.get());
                 //从ActivityManagerNative中Hook对象IActivityManager
                 ReflectUtil.setField(defaultSingleton.getClass().getSuperclass(), defaultSingleton, "mInstance", activityManagerProxy);
                 if (defaultSingleton.get() == activityManagerProxy) {
                     this.mActivityManager = activityManagerProxy;
                 }
             } catch (Exception e) {
                 e.printStackTrace();
             }
       }  
}

```

### 4.7 RXJava

##### 一、RxJava 简介

RxJava是一种基于观察者模式的响应式编程框架，其定义的角色有Observable事件流、ObservableOnSubscribe事件源头、Observer是事件订阅者。

RxJava 在切换线程时用到了两个方法 **subscribeOn**() 和 **observeOn**() 下面来分别解释一下这两个方法
 - subscribeOn() : 影响的是最开始的被观察者所在的线程。当使用多个 subscribeOn() 的时候，只有第一个 subscribeOn() 起作用；
 - observeOn() : 影响的是跟在后面的操作（指定观察者运行的线程）。所以如果想要多次改变线程，可以多次使用 observeOn；

**实现原理**

```java
public interface ObservableSource<T> {
    void subscribe(@NonNull Observer<? super T> observer);
}

public interface ObservableOnSubscribe<T> {
    void subscribe(@NonNull ObservableEmitter<T> emitter) throws Exception;
}

public abstract class Observable<T> implements ObservableSource<T> {    
    // 创建事件源
    public static <T> Observable<T> create(ObservableOnSubscribe<T> source) {
        return RxJavaPlugins.onAssembly(new ObservableCreate<T>(source));
    }

    // 订阅相关
    public final void subscribe(Observer<? super T> observer) {
    	// ...
    	subscribeActual(observer);
    }
    
    protected abstract void subscribeActual(Observer<? super T> observer);
}

public final class ObservableCreate<T> extends Observable<T> {
    final ObservableOnSubscribe<T> source;

    public ObservableCreate(ObservableOnSubscribe<T> source) {
        this.source = source;
    }
    
    // 订阅的时候会执行该方法
    protected void subscribeActual(Observer<? super T> observer) {
    	// 1 创建 CreateEmitter，也是一个适配器，可以将 Observer -> Disposable，CreateEmitter 中主要持有 observer 对象的引用，并且维护了 dispose 变量。
        CreateEmitter<T> parent = new CreateEmitter<T>(observer);
        //2 onSubscribe（）参数是 Disposable。还有一点要注意的是 onSubscribe() 是在我们执行 subscribe() 这句代码的那个线程回调的，并不受线程调度影响。
        // 给 observer 的一个回调，告诉它是否 dispose
        observer.onSubscribe(parent);

        try {
        	//3 将 ObservableOnSubscribe（源头）与 CreateEmitter（Observer，终点）联系起来，即完成订阅，此时 ObservableOnSubscribe 会向 observer 传送事件
            source.subscribe(parent);
        } catch (Throwable ex) {
            Exceptions.throwIfFatal(ex);
            parent.onError(ex);
        }
    }
    
    static final class CreateEmitter<T> extends AtomicReference<Disposable> implements ObservableEmitter<T>, Disposable {
        final Observer<? super T> observer;

        CreateEmitter(Observer<? super T> observer) {
            this.observer = observer;
        }

        
        public void onNext(T t) {
            if (t == null) {
                onError(new NullPointerException("onNext called with null. Null values are generally not allowed in 2.x operators and sources."));
                return;
            }
            // 如果没有被 dispose，会调用 Observer 的 onNext()方法
            if (!isDisposed()) {
                observer.onNext(t);
            }
        }
        
        public void onError(Throwable t) {
            if (!tryOnError(t)) {
                RxJavaPlugins.onError(t);
            }
        }
        
        public boolean tryOnError(Throwable t) {
            if (t == null) {
                t = new NullPointerException("onError called with null. Null values are generally not allowed in 2.x operators and sources.");
            }
            if (!isDisposed()) {
                try {
                    observer.onError(t);
                } finally {
                    dispose();
                }
                return true;
            }
            return false;
        }

        public void onComplete() {
            // onComplete() 和 onError() 互斥只能执行一次
            if (!isDisposed()) {
                try {
                    observer.onComplete();
                } finally {
                    dispose();
                }
            }
        }
                
        public void dispose() {
            DisposableHelper.dispose(this);
        }

        
        public boolean isDisposed() {
            return DisposableHelper.isDisposed(get());
        }
    }
}
```

**2. subscribeOn **

```java
public final Observable<T> subscribeOn(Scheduler scheduler) {
    return RxJavaPlugins.onAssembly(
        // 返回Observable，传入上游this和调度器scheduler
        new ObservableSubscribeOn<T>(this, scheduler));
}
    
public final class ObservableSubscribeOn<T> extends AbstractObservableWithUpstream<T, T> {
    final Scheduler scheduler;
    public ObservableSubscribeOn(ObservableSource<T> source, Scheduler scheduler) {
        super(source);
        this.scheduler = scheduler;
    }
    
    public void subscribeActual(final Observer<? super T> downStream) {
        final SubscribeOnObserver<T> parent = new SubscribeOnObserver<T>(downStream);
        // SubscribeOnObserver实现了Disposable，将其传递给下游的onSubscribe
        downStream.onSubscribe(parent);
        // 把source的订阅放在Runnable中，由scheduler调度
        parent.setDisposable(scheduler.scheduleDirect(new Runnable() {
            public void run() {
                source.subscribe(parent);
            }
        }));
    }
}
```

**对subscribeOn()的调用是自下向上，所以连续多次调用subscribeOn()，结果会被最上面的subscribeOn()覆盖。（生成和消费都会被覆盖）**

**3. observeOn**

```java
public final Observable<T> observeOn(Scheduler scheduler) {
    return observeOn(scheduler, false, bufferSize());
}
public final Observable<T> observeOn(Scheduler scheduler, boolean delayError, int bufferSize) {
    return RxJavaPlugins.onAssembly(
        new ObservableObserveOn<T>(this, scheduler, delayError, bufferSize));
}
// 以上代码都很熟悉了，暂不赘述
 
public final class ObservableObserveOn<T> extends AbstractObservableWithUpstream<T, T> {
    final Scheduler scheduler;
    final boolean delayError;
    final int bufferSize;
    public ObservableObserveOn(ObservableSource<T> source, Scheduler scheduler, boolean delayError, int bufferSize) {
        super(source);
        this.scheduler = scheduler; // 线程调度器
        this.delayError = delayError; // 出现错误是否立刻中断线程
        this.bufferSize = bufferSize;   //缓冲区大小，默认128
    }
    
    protected void subscribeActual(Observer<? super T> observer) {
        if (scheduler instanceof TrampolineScheduler) {
            // 默认线程则不做线程调度，直接在当前线程中调用
            source.subscribe(observer);
        } else {
            Scheduler.Worker w = scheduler.createWorker();
            source.subscribe(
                // 用Worker、和相关参数装饰observer，得到新的Observer注入上游
                new ObserveOnObserver<T>(observer, w, delayError, bufferSize));
        }
    }
  
  static final class ObserveOnObserver<T> extends BasicIntQueueDisposable<T> implements Observer<T>, Runnable {
    //省略部分代码
        public void onSubscribe(Disposable s) {
            if (DisposableHelper.validate(this.s, s)) {
                this.s = s;
                //省略部分代码，创建缓冲队列
                queue = new SpscLinkedArrayQueue<T>(bufferSize);
                actual.onSubscribe(this);
            }
    }
    
    public void onNext(T t) {
      if (done) {
        return;
      }
      if (sourceMode != QueueDisposable.ASYNC) {
        queue.offer(t); //上游的数据全部先入队列
      }
      //执行调度
      schedule();
    }
    
    void schedule() {
      if (getAndIncrement() == 0) {
        // 队列如果已经空了，则再次调度
        worker.schedule(this);
      }
    }
        
    public void run() {
        // Fused 熔断机制，默认false
        if (outputFused) {
            drainFused();
        } else {
            drainNormal();
        }
    }
    
    //该函数在Runnable所在的线程执行，从缓冲队列里拿出事件，向下游发射
    void drainNormal() {
        int missed = 1;
        final SimpleQueue<T> q = queue;
        final Observer<? super T> a = actual;
        for (;;) {
            // 如果设置了errorDelay，则不管队列是否为空，发生了错误都会中断发射，并调用observer的onError
            if (checkTerminated(done, q.isEmpty(), a)) {
                return;
            }
            for (;;) {
                boolean d = done;
                T v;
                try {
                    v = q.poll();   //队列中取数据
                } catch (Throwable ex) {
                    Exceptions.throwIfFatal(ex);
                    s.dispose();
                    q.clear();
                    a.onError(ex);
                    worker.dispose();
                    return;
                }
                boolean empty = v == null;
                if (checkTerminated(d, empty, a)) {
                    return;
                }
                if (empty) {
                    break;
                }
                // 向下游发射数据
                a.onNext(v);
            }
            missed = addAndGet(-missed);
            if (missed == 0) {
                break;
            }
        }
    }
  }
}
```

observeOn()的工作原理是把消费结果先缓存，再切换到新线程上让原始消费者消费，它和生产者是没有一点关系的，就算subscribeOn()调用了，也只是改变observeOn()这个消费者所在的线程，和OperatorObserveOn中存储的原始消费者一点关系都没有，它还是由observeOn()控制。

## 五、架构与组件

### 5.1 MVP、MVVM模型

1. Model-View-Presenter

![](https://upload-images.jianshu.io/upload_images/1633070-88cde4a00dd0454b.png?imageMogr2/auto-orient/strip|imageView2/2/w/313/format/webp)

从图中可以看出一个明显的问题，那就是**P层和V层需要互相持有引用**，理想的情况下，我们并不希望P层持有V层的引用，但由于一些原因我们必须这么做，例如将P层异步网络请求的数据返回给V层，这就必须让V层实现约定好的接口，然后在P层调用V层对象的接口方法来返回数据。这样就导致项目中可能会出现大量的接口定义，仅仅为了把P层的数据传到V层

抛开 MVP 耦合的问题先不谈，我们开发中可能会面对这样的问题，例如：网络请求必须用异步回调的方式去处理，但如果业务比较复杂，可能会出现所谓的“回调地狱”，那能不能用同步的方式实现呢？以及 Activity/Fragmentf 非正常的被销毁重新创建，例如横竖屏切换，如何保证数据不丢失？在网络请求或其它操作未正常返回前，如果页面被关闭，如何保证后续的处理不产生异常、避免内存泄漏

2. Model-View-ViewModel

<img src="https://upload-images.jianshu.io/upload_images/3060124-a79ed35f2fd27fdc?imageMogr2/auto-orient/strip|imageView2/2/w/960/format/webp" style="zoom: 67%;" />

和 MVP 相比，在 MVVM 中 ViewModel 的作用类似于Presenter，简称VM层，但VM层并不会持有V层的引用，这样耦合的问题得到了解决。

#### 5.1.2 Jetpack

 - Jetpack Lifecycle: Lifecycle 的存在，主要是为了解决`生命周期管理的一致性`问题。其原理就是使用一个无UI的ReportFragment添加到Activity里面监听onActivityCreated、onStart、onResume

**LifeCycle中两个重要的接口LifeCycleOwner和LifecycleObserver 的使用**
（1）LifecycleOwner（生命周期持有者接口）
>Activity 和Fragment 已经实现了LifecycleOwner 接口，所以，我们可以直接在Activity 和Fragment中使用getLifecycle()方法来获取lifecycle对象，来添加观察者监听。

 (2) LifecycleObserver（生命周期观察者接口）
>实现DefultLifecyceObserver接口，然后重写里面生命周期方法；
直接实现LifecycleObserver接口，然后通过注解的方式来接收生命周期的变化；

使用参考：【Android 架构组件之 LifeCycle详解】https://segmentfault.com/a/1190000015117758
原理参考：【Jetpack入门到精通（三）一文带你了解Lifecycle（原理篇）】https://www.jianshu.com/p/a627a2d33fb1

 - Jetpack LiveData
LiveData 是一个可以被观察的数据持有类，它可以感知 Activity、Fragment或Service 等组件的生命周期。简单来说，他主要有一下优点。
 - 它可以做到在组件处于激活状态的时候才会回调相应的方法，从而刷新相应的 UI。
 - 不用担心发生内存泄漏
 - 当 config 导致 activity 重新创建的时候，不需要手动取处理数据的储存和恢复。它已经帮我们封装好了。
 - 当 Actiivty 不是处于激活状态的时候，如果你想 livedata setValue 之后立即回调 obsever 的 onChange 方法，而不是等到 Activity 处于激活状态的时候才回调 obsever 的 onChange 方法，你可以使用 observeForever 方法，但是你必须在 onDestroy 的时候 removeObserver。

原理参考：【Android livedata 源码解剖】https://blog.csdn.net/gdutxiaoxu/article/details/86660776

 - Jetpack ViewModel ： ViewModel类是被设计用来以可感知生命周期的方式存储和管理 UI 相关数据，ViewModel中数据会一直存活即使 activity configuration发生变化，比如横竖屏切换的时候。

特点：
 - 1.当Activity被销毁时，我们可以使用onSaveInstanceState()方法恢复其数据，这种方法仅适用于恢复少量的支持序列化、反序列化的数据，不适用于大量数据，如用户列表或位图。而ViewModel不仅支持大量数据，还不需要序列化、反序列化操作。 
 - 2.Activity/Fragment（视图控制器）主要用于显示视图数据，如果它们也负责数据库或者网络加载数据等操作，那么一旦逻辑过多，会导致视图控制器臃肿，ViewModel可以更容易，更有效的将视图数据相关逻辑和视图控制器分离开来。 
 - 3.视图控制器经常需要一些时间才可能返回的异步调用，视图控制器需要管理这些调用，在合适的时候清理它们，以确保它们的生命周期不会大于自身，避免内存泄漏。而ViewModel恰恰可以避免内存泄漏的发生。

参考：【Jetpack入门到精通（六）一文带你了解ViewModel的使用和原理】https://www.jianshu.com/p/213db9ce4c13

 - Jetpack DataBinding ： 

原理参考：【Android DataBinding原理分析】https://www.jianshu.com/p/c56a987347ff
使用参考：【Android Jetpack - DataBinding】https://www.jianshu.com/p/fc26462a7c95

**总结：**
 - Lifecycle 的存在，主要是为了解决 生命周期管理 的一致性问题。
 - LiveData 的存在，主要是为了帮助 新手老手 都能不假思索地 遵循 通过唯一可信源分发状态 的标准化开发理念，从而在快速开发过程中 规避一系列 难以追溯、难以排查、不可预期 的问题。
 - ViewModel 的存在，主要是为了解决 状态管理 和 页面通信 的问题。
 - DataBinding 的存在，主要是为了解决 视图调用 的一致性问题。


参考： https://www.jianshu.com/p/1c18d1d3ae49

### 5.2 JSBridge组件

**客户端调用JS**

1. WebView.loadUrl

```Java
mWebView.loadUrl("file:///android_asset/index.html");
   
// after onPageFinished
mWebView.loadUrl("javascript:callJS()");
```

2. WebView.evaluateJavascript

```Java
mWebView.evaluateJavascript("javascript:callJS()", new ValueCallback<String>() {
       
    public void onReceiveValue(String value) {
        //此处为 js 返回的结果
    }
});
```

**JS调用客户端**

WebView.addJavascriptInterface()+@JavascriptInterface

**WebView 常见漏洞**

1. WebView 任意代码执行漏洞

```js
WebView mWebView = (WebView)findViewById(R.id.webView);
WebSettings msetting = mWebView.getSettings();
msetting.setJavaScriptEnabled(true);
mWebView.addJavascriptInterface(new TestJsInterface(), “testjs”);
mWebView.loadUrl(url);

function execute(cmdArgs)  {
    for (var obj in window) {  
        if ("getClass" in window[obj]) {  
            alert(obj);  
            return  window[obj].getClass().forName("java.lang.Runtime")  
                 .getMethod("getRuntime",null).invoke(null,null).exec(cmdArgs);  
        }  
    }  
}
```

解决方式：

(1)Google 在Android 4.2 版本中规定对被调用的函数以 @JavascriptInterface进行注解从而避免漏洞攻击。

(2)在Android 4.2版本之前采用拦截prompt（）进行漏洞修复。

2. WebView 密码明文存储漏洞

WebView 默认开启密码保存功能 mWebView.setSavePassword(true)，如果该功能未关闭，在用户输入密码时，会弹出提示框，询问用户是否保存密码，如果选择”是”，密码会被明文保到 /data/data/com.package.name/databases/webview.db 中，这样就有被盗取密码的危险，所以需要通过 WebSettings.setSavePassword(false) 关闭密码保存提醒功能。

**内存泄漏**

```Java
override fun onDestroy() {
    val parent = webView?.parent
    if (parent is ViewGroup) {
        parent.removeView(webView)
    }
    webView?.destroy()
    super.onDestroy()
}
```

首先注意 onDestroy 的调用时机早于 onDetachedFromWindow。因为在 WebView 的 onAttachedToWindow 时注册了一个回调(context.registerComponentCallbacks)，这个回调持有WebView的Context上下文，老版本里在 WebView 的 onDetachedFromWindow 方法里如果判断已经 destroy 了则不会走解注册逻辑，因此发生内存泄漏，所以需要在 destroy 前先确保 onDetachedFromWindow 被调用。

从 Android 5.0(Lollipop) 版本开始将 WebView 迁移到了一个独立的 APK — **Android System WebView**，因此可以单独在 Android 平台更新。

**JsBridge是通过url拦截的方式实现的。**

1. 通讯前准备

通讯的实现需要注入一段js代码，js代码的注入在页面加载完毕也就是WebViewClent的onPageFinished方法中

```java
@Override
public void onPageFinished(WebView view, String url) {
    super.onPageFinished(mWebView, url);
    //加载本地通讯桥接的js文件
    JsBridgeUtil.webViewLoadLocalJs(view, BridgeX5WebView.toLoadJs);
}
```
其中JsBridgeUtil的webViewLoadLocalJs方法负责注入js片段，其代码如下

```java
public static void webViewLoadLocalJs(WebView view, String path) {
    String jsContent = assetFile2Str(view.getContext(), path);
    view.loadUrl("javascript:" + jsContent);
}
```
负责通讯的js片段以文件形式放在asserts目录下，assetFile2Str将文件以流的方式读取出来转换成字符串格式，然后通过loadUrl就加载了通讯的js片段。

2. 通讯过程

JS调用Native层
```js
function getDeviceInfo(){
     window.WebViewJavascriptBridge.callHandler(
           'NativeHandler'
           , {'funcName'  : 'getDeviceInfo'}
           , function(responseData) {
                document.getElementById("show").innerHTML = "getDeviceInfo involved,responseData from native is " + responseData
            }
        );
}

function callHandler(handlerName, data, responseCallback) {
    _doSend({
        handlerName: handlerName,
        data: data
    }, responseCallback);
}

 function _doSend(message, responseCallback) {
    if (responseCallback) {
        var callbackId = 'cb_' + (uniqueId++) + '_' + new Date().getTime();
        responseCallbacks[callbackId] = responseCallback;
        message.callbackId = callbackId;
    }
    sendMessageQueue.push(message);
    messagingIframe.src = CUSTOM_PROTOCOL_SCHEME + '://' + QUEUE_HAS_MESSAGE;
}
```

在documentElement上增加了一个不可见的iframe标签，使用该标签来触发通讯。那么究竟是如何通讯的呢？

看一下native的WebViewClient的shouldOverrideUrlLoading方法

```java
@Override
public boolean shouldOverrideUrlLoading(WebView view, String url) {
    if (url.startsWith(JsBridgeUtil.YY_RETURN_DATA)) {
        try {
            url = URLDecoder.decode(url, "UTF-8");
        } catch (UnsupportedEncodingException e) {
            
        }
        mWebView.handlerReturnData(url);
        return true;
    } else if (url.startsWith(JsBridgeUtil.YY_OVERRIDE_SCHEMA)) {
        try {
            url = URLDecoder.decode(url, "UTF-8");
        } catch (UnsupportedEncodingException e) {
            LogUtil.e("decode url fail:" + url, e);
        }
        mWebView.flushMessageQueue();
        return true;
    } else {
        return super.shouldOverrideUrlLoading(view, url);
    }
}
```

![](http://img.wandouip.com/crawler/article/2019419/9f7866253577c15c13151f0f5fa9dac9)

参考： https://www.wandouip.com/t5i217236/

### 5.3 一键换肤

1. 获取皮肤资源包apk的资源
2. 自定义xml属性，用来标记需要换肤的view
3. 获取并相应有换肤需求的布局LayoutInflater Factory
4. 其他：扩展可自行添加所支持换肤的属性，改变状态栏颜色，改变字体

**SkinResource**

```java
public class SkinResource {
    private Resources mSkinResources;
    private String mSkinPackageName;

    public SkinResource(Context context, String skinPath) {
        try {
            //读取本地的一个 .skin的资源
            Resources sysResources = context.getResources();
            //反射获取资源管理器并指定资源路径
            AssetManager assets = AssetManager.class.newInstance();
            Method method = AssetManager.class.getDeclaredMethod("addAssetPath", String.class);
            method.setAccessible(true);
            //添加资源路径
            method.invoke(assets, skinPath);
            mSkinResources = new Resources(assets,sysResources.getDisplayMetrics(),sysResources.getConfiguration());
            //获取skin apk包的包名
            mSkinPackageName = context.getPackageManager().getPackageArchiveInfo(skinPath, PackageManager.GET_ACTIVITIES).packageName;
        }catch (Exception e){
            e.printStackTrace();
        }
    }

    public Drawable getDrawableByName(String resName){
        try {
            int resId = mSkinResources.getIdentifier(resName, "drawable", mSkinPackageName);
            Drawable drawable = mSkinResources.getDrawable(resId);
            return drawable;
        } catch (Resources.NotFoundException e) {
            e.printStackTrace();
            return null;
        }
    }

    public ColorStateList getColorByName(String resName){
        try {
            int resId = mSkinResources.getIdentifier(resName, "color", mSkinPackageName);
            ColorStateList color = mSkinResources.getColorStateList(resId);
            return color;
        } catch (Resources.NotFoundException e) {
            e.printStackTrace();
            return null;
        }
    }
}
```

**LayoutInflater.Factory2**:替换系统默认的

```java
// [BaseSkinActivity.java]
public class BaseSkinActivity extends Activity implements ISkinChangeListener {
	private SkinInflaterFactory mAppCompatViewInflater;
	
    @Override
    protected void onCreate(@Nullable Bundle savedInstanceState) {
        LayoutInflater inflater = LayoutInflater.from(this);
        //安卓源码，因为Factory只能设置一次，所以要判断一下
        if (inflater.getFactory() == null){
            LayoutInflaterCompat.setFactory2(inflater, this);
        }
        super.onCreate(savedInstanceState);
    }
}

public class SkinInflaterFactory implements LayoutInflater.Factory2 {
    /**
     * 存储那些有皮肤更改需求的View及其对应的属性的集合
     */
    private Map<View, SkinItem> mSkinItemMap = new HashMap<>();
    private AppCompatActivity mAppCompatActivity;

    public SkinInflaterFactory(AppCompatActivity appCompatActivity) {
        this.mAppCompatActivity = appCompatActivity;
    }
    @Override
    public View onCreateView(String s, Context context, AttributeSet attributeSet) {
        return null;
    }

    @Override
    public View onCreateView(View parent, String name, Context context, AttributeSet attrs) {
        boolean isSkinEnable = attrs.getAttributeBooleanValue(SkinConfig.NAMESPACE, SkinConfig.ATTR_SKIN_ENABLE, false);//是否是可换肤的view
        AppCompatDelegate delegate = mAppCompatActivity.getDelegate();
        View view = delegate.createView(parent, name, context, attrs);//处理系统逻辑
        if (view instanceof TextView && SkinConfig.isCanChangeFont()) {
            TextViewRepository.add(mAppCompatActivity, (TextView) view);
        }
		
        if (isSkinEnable || SkinConfig.isGlobalSkinApply()) {
            // 当内部的初始化操作完成后，如果判断没有创建好view，则需要我们自己去创建view
            if (view == null) {
                view = ViewProducer.createViewFromTag(context, name, attrs); // 【1】
            }
            if (view == null) {
                return null;
            }
            parseSkinAttr(context, attrs, view);
        }
        return view;
    }
}
```

【1】其实也可以使用：LayoutInflater inflater = mAppCompatActivity.getLayoutInflater();

inflater.createView(name, prefix, attrs); （系统View）或者 inflater.createView(name, null, attrs);（自定义View）

```java
private static final String[] sClassPrefixList = {
        "android.widget.",
        "android.view.",
        "android.webkit."
};

LayoutInflater inflater = mAppCompatActivity.getLayoutInflater();
//如果为系统内部的View则，通过循环这几个地方来实例化View，道理跟上面ViewProducer里面一样
if (-1 == name.indexOf('.')) {
    for (String prefix : sClassPrefixList) {
        try {
            view = inflater.createView(name, prefix, attrs);
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
        if (view != null) break;
    }
} else {
    try {
        view = inflater.createView(name, null, attrs);
    } catch (ClassNotFoundException e) {
        e.printStackTrace();
    }
}
```

**最重要方法：parseSkinAttr**()

```java
public class SkinInflaterFactory implements LayoutInflater.Factory2 {
    /**
     * 存储那些有皮肤更改需求的View及其对应的属性的集合
     */
    private Map<View, SkinItem> mSkinItemMap = new HashMap<>();
    private AppCompatActivity mAppCompatActivity;
    
	private void parseSkinAttr(Context context, AttributeSet attrs, View view) {
        //保存需要换肤处理的xml属性
        List<SkinAttr> viewAttrs = new ArrayList<>();
        //变量该view的所有属性
        for (int i = 0; i < attrs.getAttributeCount(); i++) {
            String attrName = attrs.getAttributeName(i);//获取属性名
            String attrValue = attrs.getAttributeValue(i);//获取属性值
            //如果属性是style，例如xml中设置：style="@style/test_style"
            if ("style".equals(attrName)) {
                //可换肤的属性
                int[] skinAttrs = new int[]{android.R.attr.textColor, android.R.attr.background};
                //经常在自定义View时，构造方法中获取属性值的时候使用到。
                //这里通过传入skinAttrs，TypeArray中将会包含这两个属性和值，如果style里没有那就没有 - -
                TypedArray a = context.getTheme().obtainStyledAttributes(attrs, skinAttrs, 0, 0);
                //获取属性对应资源的id，第一个参数这里对应下标的就是上面skinAttrs数组里定义的下标，第二个参数是没有获取到的默认值
                int textColorId = a.getResourceId(0, -1);
                int backgroundId = a.getResourceId(1, -1);
                if (textColorId != -1) {//如果有颜色属性
                    //<style name="test_style">
                        //<item name="android:textColor">@color/colorAccent</item>
                        //<item name="android:background">@color/colorPrimary</item>
                    //</style>
                    //以上边的参照来看
                    //entryName就是colorAccent
                    String entryName = context.getResources().getResourceEntryName(textColorId);
                    //typeName就是color
                    String typeName = context.getResources().getResourceTypeName(textColorId);
                    //创建一换肤属性实力类来保存这些信息
                    SkinAttr skinAttr = AttrFactory.get("textColor", textColorId, entryName, typeName);
                    if (skinAttr != null) {
                        viewAttrs.add(skinAttr);
                    }
                }
                if (backgroundId != -1) {//如果有背景属性
                    String entryName = context.getResources().getResourceEntryName(backgroundId);
                    String typeName = context.getResources().getResourceTypeName(backgroundId);
                    SkinAttr skinAttr = AttrFactory.get("background", backgroundId, entryName, typeName);
                    if (skinAttr != null) {
                        viewAttrs.add(skinAttr);
                    }

                }
                a.recycle();
                continue;
            }
            //判断是否是支持的属性，并且值是引用的，如：@color/red
            if (AttrFactory.isSupportedAttr(attrName) && attrValue.startsWith("@")) {
                try {
                    //去掉属性值前面的“@”则为id
                    int id = Integer.parseInt(attrValue.substring(1));
                    if (id == 0) {
                        continue;
                    }
                    //资源名字，如:text_color_selector
                    String entryName = context.getResources().getResourceEntryName(id);
                    //资源类型，如:color、drawable
                    String typeName = context.getResources().getResourceTypeName(id);
                    SkinAttr mSkinAttr = AttrFactory.get(attrName, id, entryName, typeName);
                    if (mSkinAttr != null) {
                        viewAttrs.add(mSkinAttr);
                    }
                } catch (NumberFormatException e) {
                    SkinL.e(TAG, e.toString());
                }
            }
        }
        //是否有需要换肤的属性？
        if (!SkinListUtils.isEmpty(viewAttrs)) {
            SkinItem skinItem = new SkinItem();
            skinItem.view = view;
            skinItem.attrs = viewAttrs;
            mSkinItemMap.put(skinItem.view, skinItem);
            //是否换肤
            if (SkinManager.getInstance().isExternalSkin() ||
                    SkinManager.getInstance().isNightMode()) {//如果当前皮肤来自于外部或者是处于夜间模式
                skinItem.apply();//应用于这个view
            }
        }
    }
	
    public void applySkin() {
        if (mSkinItemMap.isEmpty()) {
            return;
        }
        for (View view : mSkinItemMap.keySet()) {
            if (view == null) {
                continue;
            }
            mSkinItemMap.get(view).apply();
        }
    }    
}
```

接下来看看apply方法是如何应用到具体的View上面去的。

```java
public class SkinItem {
    public View view;
    public List<SkinAttr> attrs;

    public SkinItem() {
        attrs = new ArrayList<>();
    }

    public void apply() {
        if (SkinListUtils.isEmpty(attrs)) {
            return;
        }
        for (SkinAttr at : attrs) {
            at.apply(view);
        }
    }
}

public abstract class SkinAttr implements Cloneable {
    protected static final String RES_TYPE_NAME_COLOR = "color";
    protected static final String RES_TYPE_NAME_DRAWABLE = "drawable";
    protected static final String RES_TYPE_NAME_MIPMAP = "mipmap";
    
    protected int attrValueRefId;
    
    public void apply(View view) {
        if (!SkinResourcesUtils.isNightMode()) {
            applySkin(view);
        } else {
            applyNightMode(view);
        }
    }

    protected abstract void applySkin(View view);

    protected void applyNightMode(View view) {
    }    
    
    protected boolean isColor() {
        return RES_TYPE_NAME_COLOR.equals(attrValueTypeName);
    }    
}

public class TextColorAttr extends SkinAttr {
    @Override
    protected void applySkin(View view) {
        if (view instanceof TextView) {
            TextView tv = (TextView) view;
            if (isColor()) {
                tv.setTextColor(SkinResourcesUtils.getColorStateList(attrValueRefId));
                // -> SkinManager.getInstance().getColorStateList(resId);
            }
        }
    }    
}
```

[Android：换肤]  :  https://juejin.cn/post/6844903881013477384#heading-9
[Android 无缝换肤深入了解与使用] :  https://juejin.cn/post/6844903594152427528#heading-1

### 5.4 Gradle 插件

在 Android 下的 gradle 插件共分为 两大类，如下所示：

1、脚本插件：同普通的 gradle 脚本编写形式一样，通过 apply from: 'JsonChao.gradle' 引用。
2、对象插件：通过插件全路径类名或 id 引用，它主要有 三种编写形式，如下所示：
 - 1）、在当前构建脚本下直接编写。
 - 2）、在 buildSrc 目录下编写。
 - 3）、在完全独立的项目中编写。

1、initialization:初始化阶段

执行工程的setting.gradle文件。 解析整个工程下的所有Project，构建所有的Project对应的project对象

2、Configuration：配置阶段

解析所有project对象中的task，构建好所有的task拓扑图(有向无环图)。
这个有向无环图其实就是各个执行一个Task所依赖的其他Task而形成的一种关系图。

3、Excution:执行阶段
执行具体的task，及其依赖的task(先执行目标Task依赖的Task，再执行目标Task)

### 5.5 Git基本概念

![](https://pic1.zhimg.com/80/v2-b822ba7db3c68c9a3134d274f2eb9c44_1440w.jpg)

- git merge会生成一个新的合并点，而git rebase不会。
- merge 结果能够体现出时间线，但是rebase会打乱时间线。

**在项目中经常使用git pull来拉取代码，git pull相当于是git fetch + git merge，如果此时运行git pull -r，也就是git pull --rebase，相当于git fetch + git rebase**

### 5.6 mmap原理

一种是open一个文件，然后使用read系统调用读取文件的一部分或全部。这个read过程是这样的：内核将文件中的数据从磁盘区域读取到内核页高速缓冲区，再从内核的高速缓冲区读取到用户进程的地址空间。这里就涉及到了数据的两次拷贝：磁盘->内核，内核->用户态。

![](https://upload-images.jianshu.io/upload_images/12605489-15c5f1705546db54.png?imageMogr2/auto-orient/strip|imageView2/2/w/1200/format/webp)

从图中可以看出，read调用确实比mmap多一次copy。因为read调用，进程是无法直接访问kernel space的，所以在read系统调用返回前，内核需要将数据从内核复制到进程指定的buffer。但mmap之后，进程可以直接访问mmap的数据(page cache)。

<img src="https://upload-images.jianshu.io/upload_images/12605489-b5b0f3d90c6baa8f.png?imageMogr2/auto-orient/strip|imageView2/2/w/1200/format/webp" style="zoom:50%;" />

- 若每次写入的数据大小接近page size(4096)，那么write调用与mmap的写性能应该比较接近（因为系统调用次数相近）

- 在read上面，mmap比write的性能差别还是很大的。

### 5.7 插件化

**1. 资源插件化**

1.1 **独立资源**：单独创建AssetManager 通过反射调用addAssetPath 加载插件APK路径，再创建Resources对象

```java
public class LoadedPlugin {
    
    protected Resources createResources(Context context, String packageName, File apk) throws Exception {
        if (Constants.COMBINE_RESOURCES) {
            return ResourcesManager.createResources(context, packageName, apk);
        } else {
            Resources hostResources = context.getResources();
            AssetManager assetManager = createAssetManager(context, apk);
            return new Resources(assetManager, hostResources.getDisplayMetrics(), hostResources.getConfiguration());
        }
    }    
    
    protected AssetManager createAssetManager(Context context, File apk) throws Exception {
        AssetManager am = AssetManager.class.newInstance();
        Reflector.with(am).method("addAssetPath", String.class).call(apk.getAbsolutePath());
        return am;
    }    
    
}
```

**2. 组件插件化**

**3. Android Hook技术**: 为了保证hook的稳定性，一般拦截的点都会选择比较容易找到并且不易发生变化的对象，比如静态变量和单例

- Hook实现Activity插件化

```java
Class activityThreadClass = null;
activityThreadClass = Class.forName("android.app.ActivityThread");
Object activityThread = activityThreadClass.getMethod("currentActivityThread").invoke(null);
// 或者使用Stub库技术只在编译的时候依赖
protected void hookInstrumentationAndHandler() {
    try {
        ActivityThread activityThread = ActivityThread.currentActivityThread();
        Instrumentation baseInstrumentation = activityThread.getInstrumentation();
        final VAInstrumentation instrumentation = createInstrumentation(baseInstrumentation);
        Reflector.with(activityThread).field("mInstrumentation").set(instrumentation);
        Handler mainHandler = Reflector.with(activityThread).method("getHandler").call();
        Reflector.with(mainHandler).field("mCallback").set(instrumentation);
        this.mInstrumentation = instrumentation;
        Log.d(TAG, "hookInstrumentationAndHandler succeed : " + mInstrumentation);
    } catch (Exception e) {
        
    }
}
```

- hook SystemServices

```java
protected void hookSystemServices() {
    try {
            Singleton<IActivityManager> defaultSingleton;
    
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                defaultSingleton = Reflector.on(ActivityManager.class).field("IActivityManagerSingleton").get();
            } else {
                defaultSingleton = Reflector.on(ActivityManagerNative.class).field("gDefault").get();
            }
            IActivityManager origin = defaultSingleton.get();
            IActivityManager activityManagerProxy = (IActivityManager) Proxy.newProxyInstance(mContext.getClassLoader(), new Class[] { IActivityManager.class },
                createActivityManagerProxy(origin));
            Reflector.with(defaultSingleton).field("mInstance").set(activityManagerProxy);
            if (defaultSingleton.get() == activityManagerProxy) {
                this.mActivityManager = activityManagerProxy;
                Log.d(TAG, "hookSystemServices succeed : " + mActivityManager);
            }
        } catch (Exception e) {
            Log.w(TAG, e);
    }
}


public abstract class Singleton<T> {
    private T mInstance;
    protected abstract T create();
    public final T get() {
        synchronized (this) {
            if (mInstance == null) {
                mInstance = create();
            }
            return mInstance;
        }
    }
}
```

- Toast WindowManager$BadTokenException

>由于API 25, Android 为Toast增加了一个IBinder windowToken 去处理Toast#handleShow()，从而导致了一个运行时错误:BadTokenException
>通过以上分析showNextToastLocked()被调用后，如果此时主线程由于其它原因被阻塞导致handleShow()不能及时调用，从而触发超时逻辑导致token失效。主线程阻塞结束后，继续执行Toast的show方法时，发现token已经失效了，于是抛出BadTokenException异常从而导致上述Crash。

```java
public class Toast {
    final TN mTN;
    
    public Toast(@NonNull Context context, @Nullable Looper looper) {
        mContext = context;
        mTN = new TN(context.getPackageName(), looper);
    }    
    
    private static class TN extends ITransientNotification.Stub {
        final Handler mHandler;
        private final WindowManager.LayoutParams mParams = new WindowManager.LayoutParams();
        WindowManager mWM;
        
        TN(String packageName, @Nullable Looper looper) {
            looper = Looper.myLooper();
            mHandler = new Handler(looper, null) {
                @Override
                public void handleMessage(Message msg) {
                    switch (msg.what) {
                        case SHOW: {
                            IBinder token = (IBinder) msg.obj;
                            handleShow(token);
                            break;
                        }
                    }
                }
            };
        }
        
        public void handleShow(IBinder windowToken) {
            mView = mNextView;
            mWM = (WindowManager)context.getSystemService(Context.WINDOW_SERVICE);   
            mParams.token = windowToken;
            mWM.addView(mView, mParams);
        }
    }
}
```
hook Toast里面的mTN

```java
sField_TN = Toast.class.getDeclaredField("mTN");
sField_TN.setAccessible(true);
sField_TN_Handler = sField_TN.getType().getDeclaredField("mHandler");
sField_TN_Handler.setAccessible(true);
....
Object tn = sField_TN.get(toast);
Handler preHandler = (Handler) sField_TN_Handler.get(tn);
sField_TN_Handler.set(tn, new SafelyHandlerWarpper(preHandler));
```

Toast的展示是由NMS服务控制的，NMS服务会做一些权限、token等的校验，当通知权限一旦关闭，Toast将不再弹出。
1. 当显示一个Toast时，NMS会生成一个token，而NMS本身就是一个系统级的服务，所以由它生成的token必然拥有权限添加系统窗口。
2. NMS通过ITransientNotification也就是tn对象，将生成的token回传到我们自己的应用程序进程中。
3. 应用程序调用handleShow方法，去向WindowManager添加窗口。
4. WindowManager检查当前窗口的token是否有效，如果有效，则添加窗口展示Toast；如果无效，则抛出上述异常，Crash发生。


### 5.8 热修复

- PathClassLoader：只能加载已经安装到Android系统中的apk文件（/data/app目录），是Android默认使用的类加载器。

- DexClassLoader：可以加载任意目录下的dex/jar/apk/zip文件，比PathClassLoader更灵活，是实现热修复的重点。

**BaseDexClassLoader **

```java
public class BaseDexClassLoader extends ClassLoader {
    ...
    public BaseDexClassLoader(String dexPath, File optimizedDirectory, String libraryPath, ClassLoader parent){
        super(parent);
        this.pathList = new DexPathList(this, dexPath, libraryPath, optimizedDirectory);
    }
    ...
}
```

**BaseDexClassLoader#findClass()**

```java
public class BaseDexClassLoader extends ClassLoader {
    private final DexPathList pathList;
    protected Class<?> findClass(String name) throws ClassNotFoundException {
        List<Throwable> suppressedExceptions = new ArrayList<Throwable>();
        Class c = pathList.findClass(name, suppressedExceptions);
        if (c == null) {
            for (Throwable t : suppressedExceptions) {
                cnfe.addSuppressed(t);
            }
            throw cnfe;
        }
        return c;
    }
}

public final class DexPathList {
    private Element[] dexElements;
    
    public Class<?> findClass(String name, List<Throwable> suppressed) {
        for (Element element : dexElements) {
            Class<?> clazz = element.findClass(name, definingContext, suppressed);
            if (clazz != null) {
                return clazz;
            }
        }

        if (dexElementsSuppressedExceptions != null) {
            suppressed.addAll(Arrays.asList(dexElementsSuppressedExceptions));
        }
        return null;
    }

    static class Element {
        private final File path;
        private final DexFile dexFile;
        
        public Class<?> findClass(String name, ClassLoader definingContext, List<Throwable> suppressed) {
            return dexFile != null ? dexFile.loadClassBinaryName(name, definingContext, suppressed)
                    : null;
        }
    }
    
    private static Element[] makeDexElements(ArrayList<File> files, File optimizedDirectory, 		
                                             ArrayList<IOException> suppressedExceptions) {
        // 1.创建Element集合
        ArrayList<Element> elements = new ArrayList<Element>();
        // 2.遍历所有dex文件（也可能是jar、apk或zip文件）
        for (File file : files) {
            ZipFile zip = null;
            DexFile dex = null;
            String name = file.getName();
            ...
            // 如果是dex文件
            if (name.endsWith(DEX_SUFFIX)) {
                dex = loadDexFile(file, optimizedDirectory);

            // 如果是apk、jar、zip文件（这部分在不同的Android版本中，处理方式有细微差别）
            } else {
                zip = file;
                dex = loadDexFile(file, optimizedDirectory);
            }
            ...
            // 3.将dex文件或压缩文件包装成Element对象，并添加到Element集合中
            if ((zip != null) || (dex != null)) {
                elements.add(new Element(file, false, zip, dex));
            }
        }
        // 4.将Element集合转成Element数组返回
        return elements.toArray(new Element[elements.size()]);
    }    
}
```

热修复核心逻辑：在DexPathList.findClass()过程，一个Classloader可以包含多个dex文件，每个dex文件被封装到一个Element对象，这些Element对象排列成有序的数组dexElements。当查找某个类时，会遍历所有的dex文件，如果找到则直接返回，不再继续遍历dexElements。也就是说当两个类不同的dex中出现，会优先处理排在前面的dex文件，这便是热修复的核心精髓，将需要修复的类所打包的dex文件插入到dexElements前面。

VirtualAPK热修复案例

```java
protected ClassLoader createClassLoader(Context context, File apk, File libsDir, ClassLoader parent) {
        File dexOutputDir = getDir(context, Constants.OPTIMIZE_DIR);
        String dexOutputPath = dexOutputDir.getAbsolutePath();
        DexClassLoader loader = new DexClassLoader(apk.getAbsolutePath(), dexOutputPath, libsDir.getAbsolutePath(), parent);
        if (Constants.COMBINE_CLASSLOADER) {
            DexUtil.insertDex(loader, parent, libsDir);
        }
        return loader;
}

public class DexUtil {
    
    private static Object getDexElements(Object pathList) throws Exception {
        return Reflector.with(pathList).field("dexElements").get();
    }

    private static Object getPathList(ClassLoader baseDexClassLoader) throws Exception {
        return Reflector.with(baseDexClassLoader).field("pathList").get();
    }    
    
    public static void insertDex(DexClassLoader dexClassLoader, ClassLoader baseClassLoader, File nativeLibsDir) {
        Object baseDexElements = getDexElements(getPathList(baseClassLoader));
        Object newDexElements = getDexElements(getPathList(dexClassLoader));
        Object allDexElements = combineArray(baseDexElements, newDexElements);
        Object pathList = getPathList(baseClassLoader);
        Reflector.with(pathList).field("dexElements").set(allDexElements);
        insertNativeLibrary(dexClassLoader, baseClassLoader, nativeLibsDir);
    }    
    
    private static Object combineArray(Object firstArray, Object secondArray) {
        Class<?> localClass = firstArray.getClass().getComponentType();
        int firstArrayLength = Array.getLength(firstArray);
        int secondArrayLength = Array.getLength(secondArray);
        Object result = Array.newInstance(localClass, firstArrayLength + secondArrayLength);
        System.arraycopy(firstArray, 0, result, 0, firstArrayLength);
        System.arraycopy(secondArray, 0, result, firstArrayLength, secondArrayLength);
        return result;
    }    
}
```

**插件化/热修复的限制**

- 插件化中使用了许多反射的功能，由于Android P的到来，Google发布了一些禁令，它维护三个名单，分别是浅灰名单，深灰名单，黑名单：
- 浅灰名单中的接口还可以继续在 AndroidP 中使用，但是在未来的版本中就有可能会移到黑名单中，也可能会开发新的public API来供开发者光明正大的使用。
- 深灰名单中的接口，在Android P 的后续预览版中将不可访问，所以如果有使用深灰名单中的接口，必须马上进行整改。
- 黑名单中的接口就不允许调用了，如果调用直接就是抛异常等行为。

****

```
template<typename T>
inline Action GetMemberAction(T* member,
                              Thread* self,
                              std::function<bool(Thread*)> fn_caller_is_trusted,
                              AccessMethod access_method)
    REQUIRES_SHARED(Locks::mutator_lock_) {
  DCHECK(member != nullptr);
  HiddenApiAccessFlags::ApiList api_list = member->GetHiddenApiAccessFlags();
  Action action = GetActionFromAccessFlags(member->GetHiddenApiAccessFlags());
  // 【1】是否在白名单里面
  if (action == kAllow) {
    // Nothing to do.
    return action;
  }
  // 【2】这个方法通过回溯调用栈，通过调用者的Class来判断是否是系统代码的调用（所有系统的代码都通过BootClassLoader加载，
  // 判断ClassLoader即可），如果是系统代码，那么就允许调用（系统自己的API肯定得让它调）
  if (fn_caller_is_trusted(self)) {
    // Caller is trusted. Exit.
    return kAllow;
  }
  // 【3】豁免条件
  return detail::GetMemberActionImpl(member, api_list, action, access_method);
}
```

(1) 反射的反射通过Class获取forName方法  （2）

```java
public class Reflection {
    public static int unseal(Context context) {
        if (SDK_INT < 28) {
            return 0;
        }
        if (exemptAll()) {
            return 0;
        }
        if (unsealByDexFile(context)) {
            return 0;
        }
        return -1;
    }
    
    private static boolean unsealByDexFile(Context context) {
        byte[] bytes = Base64.decode(DEX, Base64.NO_WRAP);
        File codeCacheDir = context.getCodeCacheDir();
        File code = new File(codeCacheDir, System.currentTimeMillis() + ".dex");
       
            try(FileOutputStream fos = new FileOutputStream(code)) {
                fos.write(bytes);
            }
            DexFile dexFile = new DexFile(code);
            Class<?> bootstrapClass = dexFile.loadClass(BootstrapClass.class.getCanonicalName(), null);
            Method exemptAll = bootstrapClass.getDeclaredMethod("exemptAll");
            return  (boolean) exemptAll.invoke(null);
    }    
}

public final class BootstrapClass {
    private static Object sVmRuntime;
    private static Method setHiddenApiExemptions;
    static {
        if (SDK_INT >= Build.VERSION_CODES.P) {
            // 通过反射的反射去获取forName 方法
            try {
                Method forName = Class.class.getDeclaredMethod("forName", String.class);
                Method getDeclaredMethod = Class.class.getDeclaredMethod("getDeclaredMethod", String.class, Class[].class);

                Class<?> vmRuntimeClass = (Class<?>) forName.invoke(null, "dalvik.system.VMRuntime");
                Method getRuntime = (Method) getDeclaredMethod.invoke(vmRuntimeClass, "getRuntime", null);
                setHiddenApiExemptions = (Method) getDeclaredMethod.invoke(vmRuntimeClass, "setHiddenApiExemptions", new Class[]{String[].class});
                sVmRuntime = getRuntime.invoke(null);
            } catch (Throwable e) {
                Log.w(TAG, "reflect bootstrap failed:", e);
            }
        }
    }    
    
    public static boolean exemptAll() {
        return exempt(new String[]{"L"});
    }
    
    public static boolean exempt(String... methods) {
        if (sVmRuntime == null || setHiddenApiExemptions == null) {
            return false;
        }
        try {
            setHiddenApiExemptions.invoke(sVmRuntime, new Object[]{methods});
            return true;
        } catch (Throwable e) {
            return false;
        }
    }    
}
```





## 六 Kotlin

### 6.1 **协程**

**协程**就像非常轻量级的线程，其实就是一个线程框架，就代码而言就是lanunch 里面的代码块。线程是由系统调度的，线程切换或线程阻塞的开销都比较大。而协程依赖于线程，但是协程**挂起**时不需要**阻塞线程**，几乎是无代价的，协程是由开发者控制的。所以协程也像用户态的线程，非常轻量级，一个线程中可以创建任意个协程。

**协程**很重要的一点就是当它挂起的时候，它不会阻塞其他线程。**协程**底层库也是**异步**处理阻塞任务，但是这些复杂的操作被底层库封装起来，协程代码的程序流是顺序的，不再需要一堆的回调函数，就像同步代码一样，也便于理解、调试和开发。它是**可控的**，线程的执行和结束是由操作系统调度的，而协程可以手动控制它的执行和结束。

协程的使用

```java
implementation "org.jetbrains.kotlinx:kotlinx-coroutines-core:1.1.1"
```

**协程创建方式：**

- runBlocking:T : runBlocking启动的协程任务会阻断当前线程，直到该协程执行结束。当协程执行结束之后，页面才会被显示出来。

```kotlin
override fun onCreate(savedInstanceState: Bundle?) {
	...
    runBlocking {
        var content = fetchData()
        Log.d("Coroutine",content)
    }
}

suspend fun fetchData():String{
    delay(2000)
    return "content"
}
```

- launch:Job :

 创建一个不会阻塞当前线程、没有返回结果的 Coroutine,但会返回一个 Job 对象，可以用于控制这个 Coroutine 的执行和取消
```kotlin
override fun onCreate(savedInstanceState: Bundle?) {
    ...
    Log.e(TAG, "主线程id：${mainLooper.thread.id}")
    val job = GlobalScope.launch {
        delay(6000)
        Log.e(TAG, "协程执行结束 -- 线程id：${Thread.currentThread().id}")
    }
    println(job.isActive)
    Log.e(TAG, "主线程执行结束")
}

//Job中的方法
job.isActive
job.isCancelled
job.isCompleted
job.cancel()
jon.join()
```

 - async

async跟launch的用法基本一样，区别在于：async的返回值是Deferred，将最后一个封装成了该对象。async可以支持并发，此时一般都跟await一起使用，
```kotlin
override fun onCreate(savedInstanceState: Bundle?) {
    ...
    GlobalScope.launch {
        val result1 = GlobalScope.async {
            getResult1()
        }
        val result2 = GlobalScope.async {
            getResult2()
        }
        val result = result1.await() + result2.await()
        Log.e(TAG,"result = $result")
    }
}

private suspend fun getResult1(): Int {
    delay(3000)
    return 1
}

private suspend fun getResult2(): Int {
    delay(4000)
    return 2
}
```

**suspend 方法的定义**

`suspend` 方法的声明很简单，只需在方法或Lambda 定义前面加 `suspend` 关键字即可。suspend 方法能够使协程执行暂停，等执行完毕后在返回结果，同时不会阻塞线程。suspend 方法使用有限制，只能有两个地方允许使用 suspend 方法：

 - 在协程内部使用
 - 在另一个 suspend 方法里使用

**协程两个重要的元素：**

- Coroutine context：协程上下文
- Coroutine dispatchers ：协程调度

Coroutine dispatchers 可以指定协程运行在 Android 的哪个线程里。

我们先看下 dispatchers 有哪些种类：

|                        | 作用                          |
| ---------------------- | ----------------------------- |
| Dispatchers.Default    | 共享后台线程池里的线程        |
| Dispatchers.Main       | Android主线程                 |
| Dispatchers.IO         | 共享后台线程池里的线程        |
| Dispatchers.Unconfined | 不限制，使用父Coroutine的现场 |
| newSingleThreadContext | 使用新的线程                  |

```
class MainActivity : AppCompatActivity(),CoroutineScope by MainScope() {
    override fun onCreate(savedInstanceState: Bundle?) {
        ...
        //加载并显示数据
        loadDataAndShow()
    }

    fun loadDataAndShow(){
        GlobalScope.launch(Dispatchers.IO) {
            //IO 线程里拉取数据
            var result = fetchData() 

            withContext(Dispatchers.Main){
                //主线程里更新 UI
                text.setText(result)
            }
        }
    }

    suspend fun fetchData():String{
        delay(2000)
        return "content"
    }

    override fun onDestroy() {
        super.onDestroy()
        //取消掉所有协程内容
        cancel()
    }
}
```

参考： https://juejin.cn/post/6908271959381901325

## 七、其他

### 7.1 渠道包生成工具Walle

新一代开源Android渠道包生成工具Walle （https://tech.meituan.com/2017/01/13/android-apk-v2-signature-scheme.html）


### Flutter特点

首先，Flutter 自建了一个绘制引擎，底层是由 C++ 编写的引擎，负责渲染，文本处理，Dart VM 等；上层的 Dart Framework 直接调用引擎。避免了以往 JS 解决方案的 JS Bridge、线程跳跃等问题。

第二，引擎基于 Skia 绘制，操作 OpenGL、GPU，不需要依赖原生的组件渲染框架。

第三，Dart 的引入，是 Flutter 团队做了很多思考后的决定，Dart 有 AOT 和 JIT 两种模式，线上使用时以 AOT 的方式编译成机器代码，保证了线上运行时的效率；而在开发期，Dart 代码以 JIT 的方式运行，支持代码的即时生效（HotReload)，提高开发效率。

第四，Flutter 的页面和布局是基于 Widget 树的方式，看似不习惯，但这种树状结构解析简单，布局、绘制都可以单次遍历完成计算，而原生布局往往要往复多次计算，“simple is fast”的设计效果。
