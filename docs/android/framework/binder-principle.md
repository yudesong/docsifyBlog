---
title: Binder 原理
---

## 1. android:process=":remote"区别？

>":remote"中":"是指要在当前进程名前面附近包名的简写，"com.zhong.remote"是一种完整的写法，进程名不会再附加包名；其次，":"是属于当前应用的私有进程，
"com.zhong.remote"是全局进程，全局进程其他应用可以通过ShareUID方式跑在同一进程中(前提是两个应用ShareUID相同并且签名相同)，这两个应用可以相互访问对方私有数据。

## 2. onStart里面做了些什么？

![](https://upload-images.jianshu.io/upload_images/1467278-3a28d45b96ce5745.png?imageMogr2/auto-orient/strip|imageView2/2/w/664/format/webp)

 - onCreate:create表示创建，这是Activity生命周期的第一个方法，也是我们在android开发中接触的最多的生命周期方法。它本身的作用是进行Activity的一些初始化工作，比如使用setContentView加载布局，对一些控件和变量进行初始化等。但也有很多人将很多与初始化无关的代码放在这，其实这是不规范的。此时Activity还在后台，不可见。所以动画不应该在这里初始化，因为看不到
 - onStart:start表示启动，这是Activity生命周期的第二个方法。此时Activity已经可见了，但是还没出现在前台，我们还看不到，无法与Activity交互。其实将Activity的初始化工作放在这也没有什么问题，放在onCreate中是由于官方推荐的以及我们开发的习惯。
 - onResume:resume表示继续、重新开始，这名字和它的职责也相同。此时Activity经过前两个阶段的初始化已经蓄势待发。Activity在这个阶段已经出现在前台并且可见了。这个阶段可以打开独占设备
 - onPause:pause表示暂停，当Activity要跳到另一个Activity或应用正常退出时都会执行这个方法。此时Activity在前台并可见，我们可以进行一些轻量级的存储数据和去初始化的工作，不能太耗时，因为在跳转Activity时只有当一个Activity执行完了onPause方法后另一个Activity才会启动，而且android中指定如果onPause在500ms即0.5秒内没有执行完毕的话就会强制关闭Activity。从生命周期图中发现可以在这快速重启，但这种情况其实很罕见，比如用户切到下一个Activity的途中按back键快速得切回来。
 - onStop：stop表示停止，此时Activity已经不可见了，但是Activity对象还在内存中，没有被销毁。这个阶段的主要工作也是做一些资源的回收工作。
 - onDestroy：destroy表示毁灭，这个阶段Activity被销毁，不可见，我们可以将还没释放的资源释放，以及进行一些回收工作。
 - onRestart：restart表示重新开始，Activity在这时可见，当用户按Home键切换到桌面后又切回来或者从后一个Activity切回前一个Activity就会触发这个方法。这里一般不做什么操作。

区别：
（1）可见与不可见的区别。前者不可见，后者可见。
（2）执行次数的区别。onCreate方法只在Activity创建时执行一次，而onStart方法在Activity的切换以及按Home键返回桌面再切回应用的过程中被多次调用。因此Bundle数据的恢复在onStart中进行比onCreate中执行更合适。
（3）onCreate能做的事onStart其实都能做，但是onstart能做的事onCreate却未必适合做。如前文所说的，setContentView和资源初始化在两者都能做，然而想动画的初始化在onStart中做比较好。

参考：【深入理解Activity的生命周期】https://www.jianshu.com/p/fb44584daee3

## 3. 动画种类及其工作原理

1. Android逐帧动画
 - 这个是最常用的方式，在res/drawable目录下新建动画XML文件，如下所示
 - android:oneshot用来控制动画是否循环播放，true表示不会循环播放，false表示会循环播放
 - android:duration="200"表示每一帧持续播放的时间

```java
private AnimationDrawable animationDrawable;
img = (ImageView) findViewById(R.id.img);
img.setImageResource(R.drawable.anim_loading);
animationDrawable = ((AnimationDrawable) img.getDrawable());
animationDrawable.start(); 
```

2. Android补间动画
 - 透明度变化
 - 大小缩放变化
 - 位移变化
 - 旋转变化

```java
ScaleAnimation scale = new ScaleAnimation(1.0f, scaleXY, 1.0f, scaleXY, Animation.RELATIVE_TO_SELF, 0.5f, Animation.RELATIVE_TO_SELF, 0.5f);
scale.setDuration(durationMillis);
scale.setFillAfter(true);
ivImage.setAnimation(scale);
```

3. Android属性动画

**补间动画缺点：**
>1.作用对象局限：View 。即补间动画 只能够作用在视图View上，即只可以对一个Button、TextView、甚至是LinearLayout、或者其它继承自View的组件进行动画操作，但无法对非View的对象进行动画操作
>2.没有改变View的属性，只是改变视觉效果
>3.动画效果单一

**属性动画特点：**
>1.作用对象：任意 Java 对象，不再局限于 视图View对象
>2.实现的动画效果：可自定义各种动画效果，不再局限于4种基本变换：平移、旋转、缩放 & 透明度
>在一定时间间隔内，通过不断对值进行改变，并不断将该值赋给对象的属性，从而实现该对象在该属性上的动画效果


**ValueAnimator类 & ObjectAnimator 类的区别?**
对比ValueAnimator类 & ObjectAnimator 类，其实二者都属于属性动画，本质上都是一致的：先改变值，然后 赋值 给对象的属性从而实现动画效果。
但二者的区别在于：
 - ValueAnimator 类是先改变值，然后`手动赋值`给对象的属性从而实现动画；是`间接`对对象属性进行操作；
 - OjectAnimator 类是先改变值，然后`自动赋值`给对象的属性从而实现动画；是`直接`对对象属性进行操作；

![](https://upload-images.jianshu.io/upload_images/944365-e75e328f7e3fab59.png?imageMogr2/auto-orient/strip|imageView2/2/w/720/format/webp)

参考：【Android 属性动画】https://www.jianshu.com/p/2412d00a0ce4

## 4. 硬件绘制与软件绘制区别？

>硬件加速直观上说是依赖GPU实现图形绘制加速，软硬件加速的区别是指图形绘制究竟是GPU来处理还是CPU，如果是GPU就认为是硬件加速，反之用CPU就是软件绘制。

```java
private void draw(boolean fullRedrawNeeded) {
    ...
    if (!dirty.isEmpty() || mIsAnimating || accessibilityFocusDirty) {
        <!--关键点1 是否开启硬件加速-->
        if (mAttachInfo.mHardwareRenderer != null && mAttachInfo.mHardwareRenderer.isEnabled()) {
             ...
            dirty.setEmpty();
            mBlockResizeBuffer = false;
            <!--关键点2 硬件加速绘制-->
            mAttachInfo.mHardwareRenderer.draw(mView, mAttachInfo, this);
        } else {
          ...
           <!--关键点3 软件绘制-->
            if (!drawSoftware(surface, mAttachInfo, xOffset, yOffset, scalingRequired, dirty)) {
                return;
            }
        }
    }    
    ...
```

需要硬件加速就利用HardwareRenderer进行draw，否则走软件绘制流程的drawSoftware，就是上一篇讲过的利用Surface.lockCanvas, 向SurfaceFlinger申请一块匿名共享内存分配，同时获取一个普通的SkiaCanvas（2d），用于调用Skia库，并进行图形绘制。

硬件加速过程中包含两个步骤 ：
 - 构建阶段 ： 遍历所有视图，将需要绘制的操作缓存下来，交给单独的Render线程使用GPU进行硬件加速渲染。(这一阶段在主线程中使用CPU构建)
 - 绘制阶段 ： 调用OpenGL（即使用GPU）对构建好的视图进行绘制渲染，绘制的内容保存在Graphic Buffer 并交由 SurfaceFlinger 显示。(Android 5.0+ 使用Render Thread线程，专门负责 UI 渲染和动画显示。)

![](https://img-blog.csdnimg.cn/2019031222342298.jpg?x-oss-process=image/watermark,type_ZmFuZ3poZW5naGVpdGk,shadow_10,text_aHR0cHM6Ly9ibG9nLmNzZG4ubmV0L3FpYW41MjBhbw==,size_16,color_FFFFFF,t_70)

绘制上硬件加速有什么优势？
绘制时，软件绘制，View一般都在主线程中完成绘制。而硬件加速，一般都是在单独线程中完成绘制，如此一来，就分担了主线程很多压力，提高了UI线程的响应速度。

![]https://img-blog.csdnimg.cn/20190312232704592.png?x-oss-process=image/watermark,type_ZmFuZ3poZW5naGVpdGk,shadow_10,text_aHR0cHM6Ly9ibG9nLmNzZG4ubmV0L3FpYW41MjBhbw==,size_16,color_FFFFFF,t_70

硬件加速优化点 ：
>软件绘制（单纯使用CPU）的整个绘制过程都是在主线程进行，如果同时要响应用户输入事件，那么就很有可能造成卡顿。
>GPU 对图形的绘制渲染能力更胜一筹，如果使用 GPU 并在不同线程绘制渲染图形，那么整个流程会更加顺畅。

参考：【Android 屏幕绘制机制及硬件加速】https://blog.csdn.net/qian520ao/article/details/81144167

## 5. Binder 原理

`一次完整的 Binder IPC 通信过程通常如下所示：`
 - 对于Binder服务端进程而言：
  - Binder服务端(Service)在启动之后，通过系统调用Binde驱动在内核空间创建一个数据接收缓存区(调用binder_oepn方法执行相关的操作)
接着Binder服务端进程空间的内核接收到系统调用的指令，进而调用binder_mmap函数进行对应的处理。首先申请一块物理内存，然后建立Binder服务端(Service端)的用户空间和内核空间一块区域的映射关系(这样上述两块区域就映射在一起了)
 - 对于请求端(Client)进程而言：
  - Client向服务端发送通信发送请求，这个请求数据打包完毕之后通过系统调用先到驱动中，然后在驱动中通过copy_from_user()将数据从用户空间拷贝到内核空间的缓存区中(注意这块内核空间和Binder服务端的用户空间存在映射关系)
由于内核缓存区和接收进程的用户空间存在内存映射，因此也就相当于把数据发送到了接收进程的用户空间(只需要进行一定的偏移操作即可)，这样便完成了一次进程间的通信，从而达到了省去一次拷贝的操作

![]https://static.oschina.net/uploads/img/202101/15140138_yAWx.png

```cpp
int main(int argc, char** argv){
    sp<ProcessState> proc(ProcessState::self());
    ProcessState::self()->startThreadPool();
    IPCThreadState::self()->joinThreadPool();
}
```
因为ProcessState采用的是单例模式，所以它的构造函数是private的，我们只能通过调用ProcessState::self()来获取进程中唯一的一个ProcessState对象。

1.1 创建binder_proc
  - 当构造ProcessState并打开binder驱动之时，会调用到驱动层的binder_open()函数，而binder_proc就是在binder_open()函数中创建的。新创建的binder_proc会作为一个节点，插入一个总链表（binder_procs）中
 1.2 binder_proc中的4棵红黑树

 ![](http://static.oschina.net/uploads/img/201308/12232409_OkDA.png)
 nodes树用于记录binder实体，refs_by_desc树和refs_by_node树则用于记录binder代理。之所以会有两个代理树，是为了便于快速查找
 这4棵树的节点类型是不同的，threads树的节点类型为binder_thread，nodes树的节点类型为binder_node，refs_by_desc树和refs_by_node树的节点类型相同，为binder_ref。
 ![](http://static.oschina.net/uploads/img/201308/12232411_EArc.png)

2.1 BpBinder的transact()动作
 - 每当我们利用BpBinder的transact()函数发起一次跨进程事务时，其内部其实是调用IPCThreadState对象的transact()。
 - IPCThreadState::transact()会先调用writeTransactionData()函数将data数据整理进内部的mOut包中
 -  接着IPCThreadState::transact()会考虑本次发起的事务是否需要回复。“不需要等待回复的”事务，在其flag标志中会含有TF_ONE_WAY，表示一去不回头。而“需要等待回复的”，则需要在传递时提供记录回复信息的Parcel对象，一般发起transact()的用户会提供这个Parcel对象，如果不提供，transact()函数内部会临时构造一个假的Parcel对象。

2.1.2 talkWithDriver()
 - waitForResponse()中是通过调用talkWithDriver()来和binder驱动打交道的，说到底会调用ioctl()函数。因为ioctl()函数在传递BINDER_WRITE_READ语义时，既会使用“输入buffer”，也会使用“输出buffer”，所以IPCThreadState专门搞了两个Parcel类型的成员变量：mIn和mOut。总之就是，mOut中的内容发出去，发送后的回复写进mIn。

![](http://static.oschina.net/uploads/img/201308/15213414_UCWw.png)
