# 研发面试

**http和https的区别与联系**

HTTP协议传输的数据都是明文，因此使用HTTP协议传输隐私信息非常不安全。为了保证这些隐私数据能加密传输，于是通过 SSL 协议用于对HTTP协议传输的数据进行加密，从而就诞生了HTTPS。

HTTPS和HTTP的区别主要如下：

1. https协议需要到ca申请证书，一般免费证书较少，因而需要一定费用。
2. http是超文本传输协议，信息是明文传输，https则是具有安全性的ssl加密传输协议。
3. http和https使用的是完全不同的连接方式，用的端口也不一样，前者是80，后者是443。
4. http是无状态(每个请求都是完全独立的，每个请求包含了处理这个请求所需的完整的数据，发送请求不涉及到状态变更，也不依赖之前的状态)的；HTTPS协议是由SSL+HTTP协议构建的，http是无状态的，ssl/tls是有状态的。

![https](https://ljd1996.github.io/2018/06/29/%E8%AE%A1%E7%AE%97%E6%9C%BA%E7%BD%91%E7%BB%9C%E5%AD%A6%E4%B9%A0%E7%AC%94%E8%AE%B0/HTTPS%E8%BF%9E%E6%8E%A5%E8%BF%87%E7%A8%8B.jpg)

**Http1.0和1.1区别**

- HTTP 1.1支持长连接，使用长连接的情况下，连接成功后客户端和服务器之间用于的TCP连接不会关闭，一段时间内如果客户端再次访问这个服务器，会继续使用这一条已经建立的连接(Connection:keep-alive)。
- HTTP 1.0规定浏览器与服务器只保持短暂的连接，每次请求都需要与服务器建立TCP连接，完成处理后立即断开TCP连接。1.1中则可以在一次连接中处理多个请求。
- HTTP 1.0认为每台服务器都绑定一个唯一的IP地址，虚拟主机发展后一台物理服务器上可以存在多个虚拟主机，它们共享一个IP地址，因此添加了主机host参数。
- HTTP 1.1在1.0的基础上加入了一些cache的新特性。HTTP 1.0使用Expires头标识缓存的有效期，其值是一个绝对时间，依赖客户端的本地时间。从HTTP 1.1 开始使用Cache-Control头表示缓存状态。
- 新增了许多错误状态响应码。

**TCP三次握手四次挥手**

主要是因为这是一次全双工的，双方都需要证明自己有发送和接收的能力。握手只需要三次是因为服务端的SYN和ACK可以一次发送给客户端。

*三次握手：*

![](https://imgconvert.csdnimg.cn/aHR0cDovL2ltZy5ibG9nLmNzZG4ubmV0LzIwMTcwNjA1MTEwNDA1NjY2?x-oss-process=image/format,png)

为什么TCP客户端最后还要发一次确认呢？

防止已经失效的连接请求报文突然又传送到了服务器，从而产生错误。如果使用的是两次握手建立连接，假设有这样一种场景，客户端发送了第一个请求连接并且没有丢失，只是因为在网络结点中滞留的时间太长了，由于TCP的客户端迟迟没有收到确认报文，以为服务器没有收到，此时重新向服务器发送这条报文，此后客户端和服务器经过两次握手完成连接，传输数据，然后关闭连接。此时此前滞留的那一次请求连接，网络通畅了到达了服务器，这个报文本该是失效的，但是，两次握手的机制将会让客户端和服务器再次建立连接，这将导致不必要的错误和资源的浪费。

如果采用的是三次握手，就算是那一次失效的报文传送过来了，服务端接受到了那条失效报文并且回复了确认报文，但是客户端不会再次发出确认。由于服务器收不到确认，就知道客户端并没有请求连接。

*四次挥手：*

![](https://imgconvert.csdnimg.cn/aHR0cDovL2ltZy5ibG9nLmNzZG4ubmV0LzIwMTcwNjA2MDg0ODUxMjcy?x-oss-process=image/format,png)

1. 客户端进程发出连接释放报文，并且停止发送数据。
2. 服务器收到连接释放报文，发出确认报文，服务端就进入了CLOSE-WAIT（关闭等待）状态。
3. 客户端收到服务器的确认请求后，此时，客户端就进入FIN-WAIT-2（终止等待2）状态，等待服务器发送连接释放报文（在这之前还需要接受服务器发送的最后的数据）。
4. 服务器将最后的数据发送完毕后，就向客户端发送连接释放报文。
5. 客户端收到服务器的连接释放报文后，必须发出确认。此时，客户端就进入了TIME-WAIT（时间等待）状态。注意此时TCP连接还没有释放，必须经过2∗ *∗MSL（最长报文段寿命）的时间后，当客户端撤销相应的TCB后，才进入CLOSED状态。
6. 服务器只要收到了客户端发出的确认，立即进入CLOSED状态。

为什么客户端最后还要等待2MSL？

1. 保证客户端发送的最后一个ACK报文能够到达服务器，因为这个ACK报文可能丢失，站在服务器的角度看来，我已经发送了FIN+ACK报文请求断开了，客户端还没有给我回应，应该是我发送的请求断开报文它没有收到，于是服务器又会重新发送一次，而客户端就能在这个2MSL时间段内收到这个重传的报文，接着给出回应报文，并且会重启2MSL计时器。
2. 防止类似与“三次握手”中提到了的“已经失效的连接请求报文段”出现在本连接中。客户端发送完最后一个确认报文后，在这个2MSL时间中，就可以使本连接持续的时间内所产生的所有报文段都从网络中消失。这样新的连接中不会出现旧连接的请求报文。

为什么建立连接是三次握手，关闭连接确是四次挥手呢？

1. 当主机甲想要释放连接时会发FIN给主机B。
2. 主机乙收到甲发送的FIN，表示收到了，就会发送ACK回复。
3. 但这是乙可能还在发送数据，没有想要关闭数据口的意思，所以FIN与ACK不是同时发送的，而是等到乙数据发送完了，才会发送FIN给主机A.
4. A收到B发来的FIN，知道B的数据也发送完了，回复ACK，A等待2MSL以后，没有收到B传来的任何消息，知道B已经收到自己的ACK了，A就关闭链接，B也关闭链接了。

**Http码**

- 1xx （临时响应）请求正在处理，可能需要请求者执行某些操作。
- 2xx （成功）表示成功处理了请求的状态代码。
- 3xx （重定向） 表示要完成请求，需要进一步操作。 通常，这些状态代码用来重定向。
- 4xx （客户端错误） 这些状态代码表示客户端请求可能出错，服务器无法处理。
- 5xx （服务器错误）这些状态代码表示服务器在尝试处理请求时发生内部错误。这些错误可能是服务器本身的错误，而不是请求出错。

**浏览器打开网址流程**

1. 客户端浏览器输入URL后，检查本地是否有DNS缓存，缓存的查找顺序为：浏览器缓存-->系统缓存-->路由器缓存，缓存中没有则查找系统的hosts文件中是否有记录，如果没有则查询DNS服务器。
2. 应用层客户端浏览器根据ip及相应的端口号，构造一个http请求，包括请求头和请求体，封装在TCP包里。
3. 然后传输层TCP通过三次握手建立连接(SYN-->ACK/SYN-->ACK)，TCP进行分割数据包，输入到网络层。
4. 网络层ip协议通过查找路由表决定通过哪个路径到达服务器，把数据包发送给服务器。
5. 数据到达数据链路层，将数据发送给指定mac地址的服务器。

**滑动窗口和流量控制**

TCP 利用滑动窗口实现流量控制。流量控制是为了控制发送方发送速率，保证接收方来得及接收。拥塞控制窗口的大小取决于网络的拥塞程度，并且动态变化。发送方让自己的发送窗口取为拥塞窗口和接收方的接受窗口中较小的一个。

TCP的拥塞控制采用了四种算法，即慢开始、拥塞避免、快重传和快恢复。

- 慢开始：当主机开始发送数据时，如果立即把大量数据字节注入到网络，那么可能会引起网络阻塞，因为现在还不知道网络的符合情况。经验表明，较好的方法是先探测一下，即由小到大逐渐增大发送窗口，也就是由小到大逐渐增大拥塞窗口数值。
- 拥塞避免：让拥塞窗口cwnd缓慢增大，即每经过一个往返时间RTT就把发送放的cwnd加1。
- 快重传与快恢复：如果接收机接收到一个不按顺序的数据段，它会立即给发送机发送一个重复确认。如果发送机接收到三个重复确认，它会假定确认件指出的数据段丢失了，并立即重传这些丢失的数据段。

**HTTP是不保存状态的协议,如何保存用户状态?**

HTTP 协议自身不对请求和响应之间的通信状态进行保存，使用Session可以服务端记录用户的状态。服务端给特定的用户创建特定的 Session 之后就可以标识这个用户并且跟踪这个用户了（一般情况下，服务器会在一定时间内保存这个 Session，过了时间限制，就会销毁这个Session）。

- Cookie: 浏览器的一种数据存储方式。
- Session: 会话。服务器使用Session把用户的信息临时保存在服务器上，用户离开网站后Session会被销毁。客户端得到这个Session Id后可以存储在Cookie里。这里有个缺陷，如果Web服务器有许多台，那么下次请求如果请求到了另一个服务器上的时候就验证不了Session了。
- Token: 也用来做身份验证，但是服务器不需要存储Token信息，服务器会在用户登录成功后返回一个签名后的Token回来，下次请求带上，服务器再解密验证即可。

## Java面试

**反射**

当一个类被加载以后，Java虚拟机就会自动产生一个Class对象。通过这个Class对象我们就能获得加载到虚拟机当中这个Class对象对应的方法、成员以及构造方法的声明和定义等信息。

如果final字段值是运行时赋值的，则修改后无论通过何种方式访问获得的都是新值；基本类型、String类型直接赋值时由于JVM编译优化，编译时期用到字段的地方会直接被字段值替换，导致通过反射修改字段值后用到字段的地方仍是原值，但通过反射访问获取到的是新值（给人的错觉是没修改成功）。

**单例模式**

https://ljd1996.github.io/2019/02/07/Java%E9%9D%A2%E5%90%91%E5%AF%B9%E8%B1%A1%E8%AE%BE%E8%AE%A1%E6%A8%A1%E5%BC%8F

线程安全的懒汉模式，双重检查锁定：

```Java
public class SingleTon {
    //1、构造方法私有化
    private SingleTon() {
    }

    //2、创建类的唯一实例
    private static volatile SingleTon instance;

    //提供一个获取唯一实例的方法
    public static SingleTon getInstance() {
        if (instance == null) {
            synchronized (SingleTon.class) {
                if (instance == null) {
                    instance = new SingleTon();
                }
            }
        }
        return instance;
    }
}
```

这里之所以要加 volatile 标识，是因为 synchronized 无法禁止指令重排序，而 instance 的赋值过程可以拆分为三个步骤：

1. 申请一个内存区域（空白内存）；
2. 调用构造方法等进行初始化（写内存）；
3. 将对象引用赋值给变量；

而 2 和 3 可能发生重排序，当线程 T1 拿到锁开始创建实例，如果发生了重排序，此时 instance 已经被赋值，但是对象没有初始化，如果此时 instance 被同步到了主内存，当线程 T2 调用 getInstance 方法时，发现 instance 不为空，则直接返回使用，进而出错。

线程安全的懒汉模式，静态内部类：

```Java
public class SingleTon {
    private SingleTon() {
    }

    private static class LazyHolder {
        private static SingleTon instance = new SingleTon();
    }

    public static SingleTon getInstance() {
        return LazyHolder.instance;
    }
}
```

枚举单例：枚举量的实现其实是 public static final T 类型的未初始化变量，之后，会在静态代码中对枚举量进行初始化，所以类似于饿汉模式；Java在序列化和反序列化枚举时做了特殊的规定，枚举的writeObject、readObject、readObjectNoData、writeReplace和readResolve等方法是被编译器禁用的，因此也不存在实现序列化接口后调用readObject会破坏单例的问题；防止反射攻击。

```Java
public enum EasySingleton {
    INSTANCE;
}
```

反射攻击：反射可以获取到单例的私有构造函数，从而破坏单例。枚举单例可以避免反射攻击，如下调用newInstance会报错：

```Java
EnumSingleton enumSingleton = EnumSingleton.INSTANCE;
enumSingleton.test();
Class<EnumSingleton> cls = EnumSingleton.class;
System.out.println(enumSingleton == cls.newInstance());
```

因为类的cls.newInstance()方法最后调用了Constructor的newInstance方法：

```Java
if ((clazz.getModifiers() & Modifier.ENUM) != 0)
    throw new IllegalArgumentException("Cannot reflectively create enum objects");
```

**代理模式和装饰模式**

**注解**

运行时注解 & 编译时注解(通过JavaPoet生成Java文件)

**JDK8新特性**

- 函数式接口
- Lambda表达式
- 接口增强(default, static)
- Strean API
- Optional API

**取值范围**

基本类型：int 二进制位数：32

- 最小值：Integer.MIN_VALUE= -2147483648 （-2的31次方）
- 最大值：Integer.MAX_VALUE= 2147483647  （2的31次方-1）

**移位运算符**

*左移运算符`<<`:*

丢弃左边指定位数，右边补0，符号位可能发生变化。

- 对于 int 类型，左移位数大于等于32位操作时，会先对 32 求余后再进行左移操作。对于 long 类型，则会对 64 求余后再进行移位操作。
- 由于 double 和 float 在二进制中的表现比较特殊，因此不能来进行移位操作。
- 其它几种整形 byte, short 移位前会先转换为int类型(32位)再进行移位。

*右移运算符`>>`:*

丢弃右边指定位数，左边补上符号位，符号位不会发生变化。

- 对于 int 类型，右移位数大于等于32位操作时，会先对 32 求余后再进行右移操作。对于 long 类型，则会对 64 求余后再进行移位操作。
- 由于 double 和 float 在二进制中的表现比较特殊，因此不能来进行移位操作。
- 其它几种整形 byte, short 移位前会先转换为int类型(32位)再进行移位。

*无符号右移`>>>`:*

丢弃右边指定位数，左边补上0。也就是说，对于正数移位来说等同于`>>`，负数通过此移位运算符能移位成正数。

**原码、反码与补码**

- 原码：符号位加上真值的绝对值，即用第一位表示符号，其余位表示值。
- 反码：正数的反码是其本身，负数的反码是在其原码的基础上，符号位不变，其余各个位取反。
- 补码：正数的补码就是其本身，负数的补码是在其原码的基础上，符号位不变，其余各位取反，最后+1(即在反码的基础上+1)。

## Android面试

**性能优化你做过哪些？**

- Apk体积优化
- 编译速度：gradle官方指导，Transform合并
- 内存优化
- 启动优化
- 布局和绘制优化(动画)

**项目搭建过程中有什么经验，有用到什么gradle脚本？**

模块化+组件化+Gradle脚本，插件等

**讲一下RecyclerView的缓存机制，滑动10个，再滑回去，会有几个执行onBindView？如何实现RecyclerView的局部更新，用过payload吗，notifyItemChange方法中的参数？**

- 一级缓存：从 Scrap(mAttachedScrap 和 mChangedScrap，不需要更新或在局部更新方法里传入的 payload 不为空则 ViewHolder 会加到 mAttachedScrap 中，需要更新的且未传入 payload 则会放到 mChangedScrap 中，如果是更新时，不会从 mChangedScrap 中找缓存) 或者 mCachedViews 中返回布局和内容都有效的ViewHolder，按照position或者id进行匹配，命中一级缓存无需onCreateViewHolder和onBindViewHolder；
- 二级缓存：从 ViewCacheExtension 缓存中取，也就是用户自定义的那部分缓存；
- 三级缓存：返回布局有效，内容无效的ViewHolder。在 RecycledViewPool 中获取，这里是通过 ViewType 来查找 ViewHolder 的，如果 ViewType 匹配就会返回 ViewHolder，这个时候会再次执行 onBindViewHolder() 方法；
- 如果上面的缓存中都没有则新建 ViewHolder, 会执行 createViewHolder 方法。

一个 RecyclerView 的 item 往往由许多控件组成，当需要更新 item 中的某个状态时，如果调用 notifyItemChanged(int position) 则 item 中的每个控件都需要重新布局显示，无形中加大了内存和性能的损耗。其实就是使用了一个与之前不一样的 ViewHolder 对象。最常见的坑就是点击 item 的一个按钮，却引起同 item 的 ImageView 图片闪烁一下，可以使用 payload 参数(用来传递状态等)解决这个问题，此时更新时会复用之前的 ViewHolder 对象。

而如果需要更新整个 item 则可以不传 payload 参数。另外，多次调用 notifyItemChange() 方法，不会刷新多次，而是会合并。

**RecyclerView图片错乱——给每个item中的图片设置tag**

给图片设置tag（下文中的tag设置为了图片的url），当该图片没有tag的时候说明这里还没有开始复用，那么直接加载网络图片即可；当该图片有tag的时候并且tag和图片的url相同，说明是复用来的并且图片的url还是对的，那么这个图片直接加载即可；当图片的tag和图片url不同时，说明这个图片是复用来的，所以就需要把原来的图片先设置为占位符，然后加载网络图片。

Glide 加载图片时，为了避免一定程度上的错乱问题，以request作为tag，为每个ImageView设置了tag。所以直接setTag会报错，因为Glide取出来的Tag类型发现不是Request，可以通过 setTag(key, object) 来设置。

另外当我们快速滑动时，可以通过监听滑动状态，当处于滑动状态时，我们不需要架加载图片。因为用户此时并不关心图片是否加载出来，反而因为加载图片会带来卡顿问题，这就得不偿失了。判断只有处于滑动空闲状态时，在bindViewHolder中才去加载图片。

**attachToWindow什么时候调用？**

onResume -> onAttachedToWindow -> onDestroy -> onDetachedFromWindow

```Java
private void performTraversals() {
    final View host = mView;
    if (mFirst) {
        // 逐一调用子 View 的 view.dispatchAttachedToWindow 方法
        host.dispatchAttachedToWindow(mAttachInfo, 0);
        mAttachInfo.mTreeObserver.dispatchOnWindowAttachedChange(true);
        // ...
    }
    // ...
}
```

**Apk打包过程**

- `Merged Manifest, Merged Resource, Merged Assets --> aapt --> R.java, Compiled Resource`
- `R.java, Source Code --> Java Compiler --> .class files --> proguard --> proguarded.jar file --> dex --> .dex files`
- `Compiled Resource, .dex files, .so files... --> apkbuilder --> .apk file --> sign --> sign.apk file --> zipalign`

**圆角ImageView**

Android 原生的 Button, TextView 可以通过自定义 shape 实现圆形或圆角形状，但是 ImageView 不可以，可以通过以下方式实现：

- Canvas.clipPath(path): 该方法只留下 path 内的画布区域，需要在 draw 之前调用。当传入一个带圆角的矩形 Path 时绘制的图片自然而然就变成了圆角图片。但是该方法会有锯齿，有一些解决锯齿的方法，但可能受到硬件加速的影响而失效。
- Xfermode: 该方法可定义高，支持多图层的圆角，但是很麻烦。使用Xfermode通常来说会绘制两层，第一层称为 Dst 图层，第二层称为 Src 图层，然后根据 Xfermode 去计算两个图层的关系。
- BitmapShader: 推荐使用，使用简单，但不支持 LayerDrawable 这种复杂的定义。

BitmapShader 是 Shader 的子类，可以通过 `Paint.setShader(Shader shader)` 进行设置，其构造函数：

```Java
public BitmapShader(@NonNull Bitmap bitmap, TileMode tileX, TileMode tileY) { }
```

**优化xml inflate的时间**

- 通过 IO 操作将布局文件读至内存。
- 遍历布局文件中每一个标签，通过反射构建控件实例并填入 View 树。

**Android源码有哪些设计模式？**

- 单例模式：

```Java
// ActivityManager.getService()
public abstract class Singleton<T> {
    public Singleton() {
    }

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

- Builder模式：对话框

- 工厂模式：ViewModel生成。

- 观察者模式：RecyclerView.notifyXXX

- 代理/委托模式：AIDL会根据当前的线程判断是否要跨进程访问，如果不需要跨进程就直接返回实例，如果需要跨进程则返回一个代理。

- 装饰模式：ContextImpl和ContextWrapper

- 外观/门面模式：如startActivty等，无需关心它内部实现了什么，我们只关心它帮我们启动Activity。

- 责任链：事件分发机制

- 享元模式：线程池，Message.obtain()

- 策略模式：插值器(加速，加速等插值器)

**DVM&ART**

DVM：

- Dalvik是为32位设计的，不适用于64位CPU。
- JIT编译的执行方式，性能弱。
- JIT编译都是单次运行过程中发生，每运行一次都可能需要重新做这些工作。

ART：

- AOT编译，它是在应用程序安装时就进行的工作。
- 优化GC机制。

JIT&AOT：

- JIT：在运行时进行字节码到本地机器码的编译。
- AOT：APK安装时系统会通过一个名称为dex2oat的工具将APK中的dex文件编译成包含本地机器码的oat文件存放下来。这样做之后，在程序执行的时候，就可以直接使用已经编译好的机器码以加快效率。

JIT 和 AOT 可以互补，AOT 如果将所有字节码都转成OAT文件，那么一份代码会占用两份空间，虽然格式不一样。

ODEX：预加载。

**SPI**

SPI的优点：

- 只提供服务接口，具体服务由其他组件实现，接口和具体实现分离。

SPI的缺点：

- 配置过于繁琐
- 具体服务的实例化由ServiceLoader反射完成，生命周期不可控
- 当存在多个实现类对象时，ServiceLoader只提供了一个Iterator，无法精确拿到具体的实现类对象
- 需要读取解析配置文件，性能损耗

可以将这个读取配置的步骤通过 Gradle 插件放在编译期间搞定，可以找到具体的服务类（通过注解等），然后生成新的java文件，这个文件中包含了具体的实现类信息。SPI是java中原有的机制，在Android中可以直接使用，但是有上述提到的一些缺点，可以参考Java中的SPI机制，结合Android的环境，输出一套新的SPI机制。

**SDK开发规范**

- 文档+Demo+版本号
- 代码规范
- 版本兼容
- 接口尽量少暴露，流程清晰简洁
- 注重性能
- 分层 按模块划分 底层模块不依赖高层模块

**startActivityForResult**

onActivityResult 的返回和任务栈有关系。必须要保证 ActivityB 返回的时候要回到 ActivityA，否则无法传递数据。

## Kotlin

### 基础

闭包：Lambda表达式或者匿名函数（以及局部函数和对象表达式）可以访问其闭包，即在外部作用域中声明的变量。

**幕后字段**

如下代码会崩溃：

```Kotlin
class Person {
    var name = ""
        set(value) {
            this.name = value
        }
}

// 使用幕后字段
class Person {
    //错误的演示
    var name = ""
        set(value) {
            field = value
        }
}
```

幕后字段主要用于自定义getter和setter中，并且只能在getter和setter中访问。

**库函数**

- run: 调用某对象的run函数，在函数块内可以通过 this 指代该对象。返回值为函数块的最后一行或指定return表达式。
- apply: 调用某对象的apply函数，在函数块内可以通过 this 指代该对象。返回值为该对象自己
- let: 调用某对象的let函数，则该对象为函数的参数。在函数块内可以通过 it 指代该对象。返回值为函数块的最后一行或指定return表达式
- also: 调用某对象的also函数，则该对象为函数的参数。在函数块内可以通过 it 指代该对象。返回值为该对象自己
- with: with函数和前面的几个函数使用方式略有不同，因为它不是以扩展的形式存在的。它是将某对象作为函数的参数，在函数块内可以通过 this 指代该对象。返回值为函数块的最后一行或指定return表达式

```Kotlin
val a = with("string") {
    println(this)
    3
}
println(a)
```

**委托**

*类的委托：*

```Kotlin
interface Base {
    fun print()
}
​
class BaseImpl(val x: Int) : Base {
    override fun print() { print(x) }
}
​
class Derived(b: Base) : Base by b
​
fun main() {
    val b = BaseImpl(10)
    Derived(b).print()
}
```

*属性委托：*

属性的委托不必实现任何的接口，但是需要提供一个getValue()函数（与setValue()——对于var属性）：

```Kotlin
class Delegate {
    operator fun getValue(thisRef: Any?, property: KProperty<*>): String {
        return "$thisRef, thank you for delegating '${property.name}' to me!"
    }
 
    operator fun setValue(thisRef: Any?, property: KProperty<*>, value: String) {
        println("$value has been assigned to '${property.name}' in $thisRef.")
    }
}

class Example {
    var p: String by Delegate()
}

val e = Example()
println(e.p) // Example@33a17727, thank you for delegating ‘p’ to me!

e.p = "NEW" // NEW has been assigned to ‘p’ in Example@33a17727.
```

*延迟属性Lazy：*

lazy()是接受一个lambda并返回一个`Lazy <T>`实例的函数，返回的实例可以作为实现延迟属性的委托：第一次调用get()会执行已传递给lazy()的lambda表达式并记录结果，后续调用get()只是返回记录的结果。

```Kotlin
// lzay 后跟表达式，表达式返回值必须和属性类型一致
class LazySample {  
    val lazy: String by lazy {
        println("init!")
        "my lazy"
    }
}

fun main(args: Array<String>) {  
    val sample = LazySample()
    println("lazy = ${sample.lazy}")
    println("lazy = ${sample.lazy}")
}

->output
init!
lazy = my lazy
lazy = my lazy
```

### 协程

通常来说，协程(Coroutines)是轻量级的线程，它不需要从用户态切换到内核态，Coroutine 是编译器级的，Process 和 Thread 是操作系统级的，协程没有直接和操作系统关联，但它也是跑在线程中的，可以是单线程，也可以是多线程。协程设计的初衷是为了解决并发问题，让协作式多任务实现起来更加方便，它可以有效地消除回调地狱。

在Kotlin中，协程是一套线程 API, 就像 Java 的 Executors 和 Android 的 Handler 等，它能够在同一个代码块里进行多次的线程切换，可以用看起来同步的方式写出异步的代码，即**非阻塞式挂起**。

```Kotlin
coroutineScope.launch(Dispatchers.Main) {
    val avatar = async { api.getAvatar(id) }
    val name = async { api.getName(id) }
    val label = getLabelSuspend(avatar, name)
    show(label)
}

// 推荐使用，通过 CoroutineContext 参数去管理和控制协程的生命周期
// 例如：context = Dispatchers.Default + EmptyCoroutineContext
val coroutineScope = CoroutineScope(context)
coroutineScope.launch { getName(id) }

val id = coroutineScope.async { getName(id) }
id.await()
```

**suspend**

suspend 是挂起的意思，它挂起的对象是协程。

- 当线程执行到协程的 suspend 函数的时候，暂时不继续执行协程代码了，它会跳出协程的代码块，然后这个线程该干什么就去干什么，也就是说协程从当前线程被挂起。接下来协程会从这个 suspend 函数开始继续往下执行，不过是在这个 suspend 函数指定的线程里执行。
- 紧接着在 suspend 函数执行完成之后，协程会自动帮我们把线程再切回来，然后接着执行协程后面的代码(resume)，resume 功能是协程特有的，所以 suspend 函数必须在 协程 或者 另一个suspend函数 里被调用。

**CoroutineScope**

```Kotlin
public interface CoroutineScope {
    public val coroutineContext: CoroutineContext
}
```

- GlobeScope 启动的协程是一个单独的作用域，不会继承上层协程的作用域，其内部的子协程遵守默认的作用域规则。
- coroutineScope 启动的协程 cancel 时会 cancel 所有子协程，也会 cancel 父协程，子协程未捕获的异常也会向上传递给父协程。
- supervisorScope 启动的协程 cancel 和传递异常时，只会由父协程向子协程单向传播。MainScope 是 supervisorScope 作用域。

**CoroutineContext**

Job, CoroutineDispatcher 等都是 CoroutineContext 的子类，CoroutineContext 中有一个重载了(+)操作符的plus方法，可以将 Job 和 CoroutineDispatcher 等元素集合起来，代表一个协程的场景。

**CoroutineStart**

```Kotlin
public enum class CoroutineStart {
    DEFAULT,
    LAZY,  // start/join
    ATOMIC,
    UNDISPATCHED; // 立即在当前线程执行协程体，直到第一个suspend调用
}
```

**Dispatchers**

- Default: 指定协程体在线程池中执行
- Main
- Unconfined: 协程体运行在父协程所在的线程
- IO: 基于 Default 调度器背后的线程池，因此从 Default 切换到 IO 不会触发线程切换。

**Job&Deferred**

Job 完成时是没有返回值的，如果需要返回值的话，应该使用 Deferred，它是 Job 的子类。

**MainScope**

Android 中一般不建议使用 GlobalScope, 因为它会创建一个顶层协程，需要保持所有对 GlobalScope 启动的协程的引用，然后在 Activity destory 等场景的时候 cancel 掉这些的协程，否则就会造成内存泄露等问题。

```Kotlin
public fun MainScope(): CoroutineScope = ContextScope(SupervisorJob() + Dispatchers.Main)
```

**lifecycleScope**

```Kotlin
lifecycleScope.launchWhenCreated {
}
```

**liveData**

**ViewModel协程**

都是基于这些组件的特性封装的CoroutineScope等。

**协程的状态机**

invokeSuspend()

当挂起函数已经有结果时则直接返回，否则挂起父协程，然后将 ResumeAwaitOnCompletion 插入一个队列(state.list)中。在 async 执行完成后会调用 ResumeAwaitOnCompletion 来 resume 被挂起的协程的。

**delay&yield**

- delay 的逻辑类似于 Handle 机制，将 resumeUndispatched 封装的 Runnable 放到一个队列中，在延迟的时间到达便会执行 resume 恢复协程。
- yield 方法作用是挂起当前协程，这样可以让该协程所在线程运行其他逻辑，当其他协程执行完成或也调用 yield 让出执行权时，之前的协程可以恢复执行。调用到 dispatcher.dispatch 方法将协程分发到调度器队列中，这样线程可以执行其他协程，等到调度器再次执行到该协程时，会 resume 该协程。

**原理**

- 第一层包装: launch & async 返回的 Job, Deferred 继承自 AbstractCoroutine, 里面封装了协程的状态，提供了 cancel 等接口；
- 第二层包装: 编译器生成的 SuspendLambda 子类，封装了协程的真正执行逻辑，其继承关系为 SuspendLambda -> ContinuationImpl -> BaseContinuationImpl, 它的 completion 参数就是第一层包装实例；
- 第三层包装: DispatchedContinuation, 封装了线程调度逻辑，它的 continuation 参数就是第二层包装实例。

这三层包装都实现了 Continuation 接口，通过代理模式将协程的各层包装组合在一起，每层负责不同的功能，如下图：

![](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/9047de897d71447aa30e5b50b9e0a917~tplv-k3u1fbpfcp-zoom-1.image)

**线程调度**

调度器父类是拦截器(也是上下文)，上下文 CoroutineContext 可以看成一个以 Key 为索引的集合:

```Kotlin
coroutineContext[Job]

// 这个Job是伴生对象，也可以用 coroutineContext[Job.Key]
public interface Job : CoroutineContext.Element {
    public companion object Key : CoroutineContext.Key<Job>
}
```

所有协程启动的时候，都会有一次 Continuation.resumeWith 的操作(则如果有拦截器，那么拦截器每次都会执行)，这一次操作对于调度器来说就是一次调度的机会，我们的协程有机会调度到其他线程的关键之处就在于此。

在 Android 平台上主线程调度通过 HandlerDispatcher 实现。其它线程通过线程池调度。

- Default: 线程池
- Unconfined: 直接执行
- IO: 线程池，基于 Default 调度器背后的线程池，并实现了独立的队列和限制(取64或内核数的较大值，可能是为了防止Default线程池中所有线程都用来做IO阻塞任务了)，因此协程调度器从 Default 切换到 IO 并不会触发线程切换。

**取消与异常**

- 父协程需要等待所有子协程处于完成或者取消状态才能完成自身。
- 协程调用 cancel 时会取消它的所有子协程，默认不会取消它的父协程(被取消的协程会在挂起点抛出 CancellationException 异常且它会被协程的机制所忽略，当前协程不会再继续执行)。
- 当协程发生未捕获的异常时会取消它的所有子协程，且不会接着执行自身，可能会取消它的父协程(默认会取消)，默认会一步步取消上层的协程，最后取消根协程，且根协程处理异常。当异常属于 CancellationException 或者使用了 SupervisorJob 和 supervisorScope 时，不会影响父协程，原理是重写了 childCancelled 方法。
- launch 协程和 actor 协程默认处理异常的方式在 JVM 中是打印堆栈信息，在 Android 中会崩溃(参考Android异常机制)，可以自定义 CoroutineExceptionHandler 来处理异常。
- async 协程本身不会处理异常，自定义 CoroutineExceptionHandler 无效，但是会在 await 恢复调用者协程时抛出异常。

## JVM

### JVM内存结构

方法区、堆、虚拟机栈、本地方法栈、程序计数器，方法区和堆是由线程共享的数据区，其他几个是线程隔离的数据区。

- 虚拟机栈：描述Java方法执行的内存模型：方法执行时会创建一个栈用于储存局部变量表、操作数栈、动态链接、方法出口等信息。局部变量表存放了编辑期可知的各种基本数据类型（boolean、byte、char、short、int、float、long、double）、对象引用（refrence）类型
- 堆：存放对象实例，几乎所有的对象实例都在这里分配内存(基本数据类型除外)。
- 方法区：储存已被虚拟机加载的类信息、常量、静态变量、String对象(常量池)和方法等数据。常量池存放编译期生成的各种字面量和符号引用。对于同一个方法的调用，同一个类的不同实例调用的都是存在方法区的同一个方法。

### 垃圾回收

判断对象存活：

- 引用计数器法：objA指向objB，而objB又指向objA，互相引用的问题
- 可达性分析算法：通过一系列的成为“GC Roots”的对象作为起始点，从这些节点开始向下搜索，搜索所走过的路径成为引用链，当一个对象到GC ROOTS没有任何引用链相连时，则证明此对象是不可用的

Java语言中GC Roots的对象包括下面几种：

- 虚拟机栈（栈帧中的本地变量表）中引用的对象
- 本地方法栈JNI（Native方法）引用的对象
- 方法区中类静态属性引用的对象
- 方法区中常量引用的对象

引用：

- 强引用
- SoftReference：SoftReference 会尽可能长的保留引用直到 JVM 内存不足时才会被回收, 这一特性使得 SoftReference 非常适合缓存应用
- WeakReference：被引用关联的对象只能生存到下一次垃圾收集发生之前，当垃圾收集器工作时，无论当前内存是否足够都会回收掉只被弱引用关联的对象
- PhantomReference：get() 方法永远返回 null

    ```Java
    public void weakReference() {  
        Object referent = new Object();  
        WeakReference<Object> weakRerference = new WeakReference<Object>(referent);  
    
        assertSame(referent, weakRerference.get());  
    
        referent = null;  
        System.gc();  
    
        /** 
        * 一旦没有指向 referent 的强引用, weak reference 在 GC 后会被自动回收 
        */  
        assertNull(weakRerference.get());  
    }
    ```

**Reference&ReferenceQueue**

Reference 是上面引用的父类，看一下 Reference 的四个状态：

![Reference状态](https://user-gold-cdn.xitu.io/2020/5/4/171dcca224515c66?imageView2/0/w/1280/h/960/format/webp/ignore-error/1)

Reference 的构造方法：

```Java
Reference(T referent) {
    this(referent, null);
}

Reference(T referent, ReferenceQueue<? super T> queue) {
    this.referent = referent;
    this.queue = queue;
}
```

对于带 ReferenceQueue 的Reference，GC 会把要回收对象的 Reference 放到 ReferenceQueue 中，后续该 Reference 需要开发者自行处理(poll等)。WeakHashMap 就是利用 ReferenceQueue 来清除 key 已经没有强引用的 Entry 的。

垃圾回收算法：

- 标记—清除算法：标记出所有需要回收的对象，在标记完成后统一回收所有被标记的对象。不足：1.效率；2.标记清除后会产生大量不连续的内存碎片，可能导致需要分配较大的对象时无法找到足够的连续内存而不得不提前触发另一次垃圾收集动作。
- 标记整理算法：让所有存活的对象都向一端移动，然后直接清理掉端边界以外的内存。
- 复制算法：将内存划分为大小相等的两块，每次只使用其中的一块。当这块的内存用完了，就将还存活着的对象复制到另外一块上面，然后再把已使用过的内存空间一次清理掉。不足之处：将内存缩小为了原来的一半。
- 分代收集算法：根据对象存活周期的不同将内存划分为几块，一般把java堆分为新生代和老年代，根据各个年代的特点采用最适当的收集算法。在新生代中，每次垃圾收集时都发现有大批对象死去，只有少量存活，那就选用复制算法，只需要付出少量存活对象的复制成本就可以完成收集。而老年代中因为对象存活率高、没有额外空间对它进行分配担保，就必须使用标记清除或者标记整理算法来进行回收。

新生代：1个Eden区和2个Survivor区（分别叫from和to）。

- Eden区：Java新对象的出生地（如果新创建的对象占用内存很大，则直接分配到老年代）。当Eden区内存不够的时候就会触发MinorGC，对新生代区进行一次垃圾回收。
- ServivorTo：保留了一次MinorGC过程中的幸存者。
- ServivorFrom：上一次GC的幸存者，作为这一次GC的被扫描者。

GC开始时对象只会存在于Eden区和名为“From”的Survivor区，Survivor区“To”是空的。接着进行GC，Eden区中所有存活的对象都会被复制到“To”，而在“From”区中，仍存活的对象会根据他们的年龄值来决定去向。年龄达到一定值的对象会被移动到年老代中，没有达到阈值的对象会被复制到“To”区域。经过这次GC后，Eden区和From区已经被清空，“From”和“To”交换角色。

老年代：老年代的对象比较稳定，所以MajorGC不会频繁执行。在进行MajorGC前一般都先进行了一次MinorGC，使得有新生代的对象晋身入老年代，导致空间不够用时才触发。当无法找到足够大的连续空间分配给新创建的较大对象时也会提前触发一次MajorGC进行垃圾回收腾出空间。

### Class组成

Class文件是一组以8位字节为基础单位的二进制流，当遇到需要占用8位字节以上空间的数据项时，则会按照高位在前的方式分割成若干个8位字节进行存储。Class文件由无符号数和表构成：

- 无符号数属于基本的数据类型，以u1、u2、u4、u8来分别代表1个字节、2个字节、4个字节和8个字节的无符号数，无符号数可以用来描述数字、索引引用、数量值或者按照UTF-8编码构成字符串值。
- 表是由多个无符号数或者其他表作为数据项构成的复合数据类型，所有表都习惯性地以“_info”结尾。表用于描述有层次关系的复合结构的数据，整个Class文件本质上就是一张表。

![Class文件组成](https://ljd1996.github.io/2018/06/11/JVM%E5%AD%A6%E4%B9%A0%E7%AC%94%E8%AE%B0/class%E6%96%87%E4%BB%B6%E7%BB%93%E6%9E%84.png)

![常量池](https://ljd1996.github.io/2018/06/11/JVM%E5%AD%A6%E4%B9%A0%E7%AC%94%E8%AE%B0/%E5%B8%B8%E9%87%8F%E6%B1%A0%E5%86%85%E5%AE%B9.png)

### 类的加载

将class文件数据读入内存，将其放在方法区内，然后在堆区创建一个 java.lang.Class 对象，用来封装类在方法区内的数据结构。步骤：加载、（验证、准备、解析）连接、初始化。

- 加载：将class字节流转化为方法区的数据结构，并在堆区生成 java.lang.Class 对象，作为对方法区中这些数据的访问入口。加载是可控性最强的阶段，可以使用自定义类加载器加载。
- 验证：确保Class文件的字节流中包含的信息符合虚拟机的要求，并且不会危害虚拟机自身的安全。
- 准备：为类的静态变量分配内存，并将其初始化为默认值（数据类型默认的零值），这些内存都将在方法区中分配。如果是被final和static修饰的常量(基本类型和String)，那么在准备阶段变量就会被初始化为ConstantValue属性所指定的值。
- 解析：将符号引用替换为直接引用（指针），针对类或接口、字段、类方法、接口方法、方法类型等。
- 初始化：为类的静态变量赋予正确的初始值。

类初始化时机：

- 创建类的实例，也就是new的方式
- 访问某个类或接口的静态变量(非ConstantValue)，或者对该静态变量赋值
- 调用类的静态方法
- 反射（如 Class.forName(“com.shengsiyuan.Test”)）
- 初始化某个类的子类，则其父类也会被初始化
- Java虚拟机启动时被标明为启动类的类(main)，直接使用 java.exe命令来运行某个主类

双亲委派模型：如果一个类加载器收到了类加载的请求，它首先不会自己去尝试加载这个类，而是把请求委托给父加载器去完成，依次向上，因此，所有的类加载请求最终都应该被传递到顶层的启动类加载器中，只有当父加载器在它的搜索范围中没有找到所需的类时，即无法完成该加载，子加载器才会尝试自己去加载该类。

双亲委派优势：避免重复加载 + 避免核心类篡改。

采用双亲委派模式的是好处是Java类随着它的类加载器一起具备了一种带有优先级的层次关系，通过这种层级关可以避免类的重复加载，当父亲已经加载了该类时，就没有必要子ClassLoader再加载一次。其次是考虑到安全因素，java核心api中定义类型不会被随意替换，假设通过网络传递一个名为java.lang.Integer的类，通过双亲委托模式传递到启动类加载器，而启动类加载器在核心Java API发现这个名字的类，发现该类已被加载，并不会重新加载网络传递的过来的java.lang.Integer，而直接返回已加载过的Integer.class，这样便可以防止核心API库被随意篡改。

## 集合

### Map

#### HashMap

- HashMap 是一个最常用的Map，它根据键的HashCode值存储数据，根据键可以直接获取它的值，具有很快的访问速度。HashMap最多只允许一条记录的键为Null。在JDK1.8中，链表⻓度⼤于8的时候，链表会转成红⿊树。
- DEFAULT_INITIAL_CAPACITY: Table数组的初始化长度 = 16。
- DEFAULT_LOAD_FACTOR: 负载因子默认值为 0.75。当 `元素的总个数>当前数组的长度 * 负载因子` 时数组会扩容为原来的两倍。
- TREEIFY_THRESHOLD: 链表树化阙值默认值为 8 。表示在一个node（Table）节点下的值的个数大于8时候，会将链表转换成为红黑树。
- UNTREEIFY_THRESHOLD: 红黑树链化阙值：默认值为 6 。表示在进行扩容期间，单个Node节点下的红黑树节点的个数小于6时候，会将红黑树转化成为链表。
- MIN_TREEIFY_CAPACITY: 64 最小树化阈值，当Table所有元素超过该值时才会进行树化（为了防止前期阶段频繁扩容和树化过程冲突）。
- HashMap中存储的是泛型，因此不能是基础类型，可能会产生自动装箱的消耗，创建新的装箱对象。

**为什么是2次幂的初始容量，为什么扩容也是2倍？**

因为计算下标时采用的是 (n - 1) & hash 方式，位运算特别高效，按位与 `&` 的计算方法是，只有当对应位置的数据都为1时，运算结果也为1，当 HashMap 的容量是 2 的 n 次幂时，(n-1) 的 2 进制也就是 `1111111***111` 这样形式的，这样与添加元素的 hash 值进行位运算时，能够充分的散列，使得添加的元素均匀分布在 HashMap 的每个位置上，减少hash碰撞，避免形成链表的结构，使得查询效率降低！

**为什么使用链表+数组？⽤ LinkedList/ArrayList 代替数组结构可以吗？**

在对key值进行散列取到下标以后，放入到数组中时，难免出现两个key值不同，但是却放入到下标相同的格子中，此时我们就可以使用链表来对其进行链式的存放。数组的查找效率比 LinkedList 大，所以使用数组。另外 ArrayList 底层虽然也是数组，但它是 1.5 倍扩容机制。

**put方法**

1. 对 key 做 hash 运算，计算 index；
2. 如果没碰撞直接放到数组⾥；如果碰撞了则以链表的形式存在数组后；
3. 如果碰撞导致链表过⻓(⼤于等于TREEIFY_THRESHOLD)，就把链表转换成红⿊树(JDK1.8中的改动)；
4. 如果节点已经存在就替换 old value(保证key的唯⼀性)；
5. 如果达到了扩容条件则扩容。

**resise方法**

HashMap 的扩容实现机制是将原 table 数组中所有的 Entry 取出来，重新对其 Hashcode 做 Hash 散列到扩容后新的 Table 中。

**get方法**

1. 对 key 做 hash 运算，计算 index；
2. 如果与数组⾥的第⼀个节点直接命中，则直接返回；
3. 如果有冲突，则去查找对应的 Entry；若为树则为 O(logn)；若为链表则为 O(n)。

#### ArrayMap

int[] mHashes和Object[] mArray，mHashes用来存放key的hashcode值，mArray用来存储key与value的值。相比HashMap会占用更少的内存空间。依旧存在自动装箱的消耗。

```Java
int[] mHashes;
Object[] mArray;

mHashes[index] = hash;
mArray[index<<1] = key;  //等同于 mArray[index * 2] = key;
mArray[(index<<1)+1] = value; //等同于 mArray[index * 2 + 1] = value;
// 注：向左移一位的效率要比 乘以2倍 高一些。
```

查找数据分成两步：

1.根据key的hashcode找到在mHashes数组中的索引值，mHashes是一个有序数组，查找元素的时候使用的是二分查找。
2.根据上一步的索引值去查找key所对应的value值

在元素的新增和删除过程中，会频繁出现多个容量为BASE_SIZE和2 * BASE_SIZE的int数组和Object数组(put方法增加数据，扩大容量；remove方法删除数据，减小容量)。ArrayMap设计者为了避免创建不必要的对象，减少GC的压力，采用了类似对象池的优化设计。

#### SparseArray

```Java
private int[] mKeys;
private Object[] mValues;
```

SparseArray 比 HashMap 更省内存，某些条件下性能更好，因为它避免了对key的自动装箱。ArrayMap 与 SparseArray 最大的一点不同就是 ArrayMap 的 key 可以为任意的类型，而 SparseAraay 的 key 只能是整型。

#### ConcurrentHashMap

通过把整个Map分为N个Segment,可以提供相同的线程安全,但是效率提升N倍,默认提升16倍。(读操作不加锁,由于HashEntry的value变量是 volatile的,也能保证读取到最新的值。)

#### HashTable

实现线程安全的方式是在修改数据时锁住整个HashTable，因此也导致了 HashTable在写入时会比较慢。

#### LinkedHashMap

LinkedHashMap 直接继承自 HashMap, 内部维护了一个 LinkedList 双向链表。LinkedHashMap 保存了记录的插入顺序，在用 Iterator 遍历 LinkedHashMap 时，先得到的记录是先插入的，它还可以在此基础上再根据访问顺序(get, put)来排序，可以用来实现 Lru 算法。

LinkedHashMap 实现了自己的迭代器，其迭代是通过双向链表实现的。在遍历的时候会比 HashMap 慢，不过有种情况例外，当HashMap容量很大，实际数据较少时，遍历起来可能会比 LinkedHashMap 慢，因为LinkedHashMap的遍历速度只和实际数据有关，和容量无关，而HashMap的遍历速度和容量有关。

维护访问顺序：在 putVal/get/repalce 方法最后都调用了 afterNodeAccess 方法将被访问节点移动到链表最后。

#### TreeMap

TreeMap 内部是红黑树，能把它保存的记录根据键排序，默认是按键值的升序排序，也可以指定排序的比较器

#### 总结

- HashMap : 内存占用较大，增、删的效率较高，改、查的效率一般
- ArrayMap: 内存占用较小，改、查的效率高，增、删的效率较低
- SparseArray : 内存占用较小，改、查的效率高，增、删的效率低，且主键是数字

### CopyOnWriteArrayList

CopyOnWriteArrayList使用了一种叫写时复制的方法，当有新元素添加到CopyOnWriteArrayList时，先从原有的数组中拷贝一份出来，然后在新的数组做写操作，写完之后，再将原来的数组引用指向到新数组。

### PriorityQueue

PriorityQueue 默认是小根堆，容量没有界限，会在指定的初始容量基础上扩容，默认排序是自然排序，队头元素是最小元素。

### BlockingQueue

- ArrayBlockingQueue: 此队列创建时必须指定大小，基于数组的阻塞队列实现。
- LinkedBlockingQueue: 基于链表的阻塞队列。
- SynchronousQueue: SynchronousQueue是一个没有数据缓冲的BlockingQueue(队列只能存储一个元素)，生产者线程对其的插入操作put必须等待消费者的移除操作take，反过来也一样，消费者移除数据操作必须等待生产者的插入。

```Java
// ArrayBlockingQueue
final Object[] items;
final ReentrantLock lock;
private final Condition notEmpty;
private final Condition notFull;

public E take() throws InterruptedException {
    final ReentrantLock lock = this.lock;
    lock.lockInterruptibly();
    try {
        while (count == 0)
            notEmpty.await();
        return dequeue();
    } finally {
        lock.unlock();
    }
}

private void enqueue(E x) {
    final Object[] items = this.items;
    items[putIndex] = x;
    if (++putIndex == items.length) putIndex = 0;
    count++;
    notEmpty.signal();
}
```

### Stack

继承自Vector

### Set

- 无序，不可重复。

**HashSet**

HashSet 底层用的是 HashMap:

```Java
public class HashSet<E> extends AbstractSet<E> implements Set<E>, Cloneable, java.io.Serializable {
    private transient HashMap<E,Object> map;
    private static final Object PRESENT = new Object();

    public boolean add(E e) {
        return map.put(e, PRESENT)==null;
    }

    public boolean remove(Object o) {
        return map.remove(o)==PRESENT;
    }
}
```

HashSet导致的内存泄漏：把一个对象存储进hashSet集合后，修改这个对象中参与计算hash的变量的值，这时这个对象的hash值也会随之改变，那么这么对象不可以正常地被删除。

**TreeSet**

TreeSet采用的数据结构是红黑树，我们可以让它按指定规则对其中的元素进行排序。

**ConcurrentSkipListSet**

- 它是一个有序的、线程安全的Set，相当于线程安全的TreeSet。
- 它内部拥有ConcurrentSkipListMap实例，本质上就是一个ConcurrentSkipListMap，只不过仅使用了Map中的key。

## 并发

https://ljd1996.github.io/2019/10/21/Java%E5%B9%B6%E5%8F%91/

### Runnable, Callable, Future, FutureTask

**Runnable**

```Java
public interface Runnable {
    public abstract void run();
}
```

**Callable**

```Java
public interface Callable<V> {
    V call() throws Exception;
}
```

**Future**

Future就是对于具体的Runnable或者Callable任务的执行结果进行取消、查询是否完成、获取结果、设置结果操作。

```Java
public interface Future<V> {
    boolean cancel(boolean mayInterruptIfRunning);
    boolean isCancelled();
    boolean isDone();
    V get() throws InterruptedException, ExecutionException;
    V get(long timeout, TimeUnit unit) throws InterruptedException, ExecutionException, TimeoutException;
}
```

**FutureTask&RunnableFuture**

```Java
public interface RunnableFuture<V> extends Runnable, Future<V> {
    void run();
}

public class FutureTask<V> implements RunnableFuture<V> {
    // ...
}
```

FutureTask一个可取消的异步计算，FutureTask 实现了Future的基本方法，提空 start cancel 操作，可以查询计算是否已经完成，并且可以获取计算的结果。结果只可以在计算完成之后获取，get方法会阻塞当计算没有完成的时候。

```Kotlin
val futureTask = FutureTask(object : Callable<Int> {
    override fun call(): Int {
        Thread.sleep(1000)
        return 100
    }
})
val t = Thread(futureTask)
t.start()
println(futureTask.get())
```

### 基础

Sleep在阻塞的时候不会释放锁，而Wait在阻塞的时候会释放锁 (不释放锁的话, 其他线程就无法唤醒该线程了)

**线程中断机制**

线程中断是给目标线程发送一个中断信号，开发者可以监听线程的中断状态选择是否停止执行线程逻辑。对于阻塞线程的方法如 sleep, wait 等会在中断状态后抛出 InterruptedException 异常。

- thread.interrupt: 中断目标线程，给目标线程发一个中断信号，线程被打上中断标记。
- Thread.interrupted: 判断目标线程是否被中断，会清除中断标记。
- thread.isInterrupted: 判断目标线程是否被中断，不会清除中断标记。

**CAS**

CAS (Compare-And-Swap) 是一种硬件对并发的支持，针对多处理器操作而设计的处理器中的一种特殊指令。CAS是乐观锁技术。CAS 即我认为位置 V 应该包含值 A；如果包含该值，则将 B 放到这个位置；否则，不要更改该位置，只告诉我这个位置现在的值即可。

**ABA问题**

出现原因：

1. 线程1读取出指定内存地址的数据A，加载到寄存器，此时读取出来的原值不仅将作为要被计算的值A，还会作为比较值A。
2. 此时线程1的cpu被线程2抢占了，线程2也从同样的内存地址中读取了同样的数据A，线程2还比线程1先执行完，线程2产生了新数据B，并且遵守了CAS原理把新数据B存入该内存地址（这个时候内存的值由A被该为B）。
3. 线程2执行完之后，线程1又没抢过其它线程，此时cpu被线程3抢占，之后步骤和第2步一样，线程3从同样的内存地址中读取了数据B，线程3比线程1先执行完，线程3产生了新数据A（不意味着此A就是彼A，已经被替换了），并且遵守了CAS原理把新数据A存入该内存地址（这个时候内存的值由B又变为A）。
4. 此时线程1执行完了，要遵守CAS原理存入数据，然后比较值A是原来的A，而执行内存地址中的A是被替换过的了，但原A的值与内存中的A值是相等的，根据CAS，线程1会把新的执行结果存入该内存地址。

解决办法：加版本号，多一步比较版本号。

**锁类型**

- 乐观锁：认为读多写少，遇到并发写的可能性低。读数据不上锁，写数据时判断一下在此期间别人有没有去更新这个数据，采取在写时先读出当前版本号，然后加锁操作（比较跟上一次的版本号，如果一样则更新），如果失败则要重复读-比较-写的操作。java中的乐观锁基本都是通过CAS操作实现的
- 悲观锁：认为写多，遇到并发写的可能性高。Synchronized 是悲观锁。
- 可重入锁
- (非)公平锁：非公平锁会通过 CAS 操作判断当前有没有线程占用锁，没有则直接占用成功。
- 共享锁：允许多个线程同时获取锁，并发访问共享资源，如：ReadWriteLock的读锁。
- 独占锁：每次只能有一个线程能持有锁，它是悲观的加锁策略。ReentrantLock就是以独占方式实现的互斥锁。
- 读写锁：将对一个资源的访问分成了一个读锁和一个写锁。它允许一个资源可以被多个读操作访问，或者被一个写操作访问，但两者不能同时进行。

**Java锁**

在 Java 对象的数据结构中有一部分称为 MarkWord, 在其内有锁状态相关的标志位。Java 锁的状态总共有四种，级别由低到高依次为：无锁、偏向锁、轻量级锁、重量级锁，锁状态只能升级，不能降级。

**自旋**

自旋就是线程在不满足某种条件的情况下，一直循环做某个动作(空代码)，避免用户线程和内核的切换的消耗。

**偏向锁**

初次执行到同步代码块的时候，锁对象变成偏向锁。执行完同步代码块后，线程并不会主动释放偏向锁，当第二次到达同步代码块时，线程会判断此时持有锁的线程是否就是自己。如果是则正常往下执行。由于之前没有释放锁，这里也就不需要重新加锁。如果自始至终使用锁的线程只有一个，很明显偏向锁几乎没有额外开销，性能极高。

偏向锁的撤销需要等待全局安全点，即在某个时间点上没有字节码正在执行时，它会先暂停拥有偏向锁的线程，然后判断锁对象是否处于被锁定状态，撤销偏向锁后恢复到无锁或轻量级锁的状态。

如果线程竞争激烈，那么应该禁用偏向锁。

**轻量级锁(自旋锁)**

轻量级锁是由偏向锁升级来的，偏向锁运行在一个线程进入同步块的情况下，当第二个线程访问偏向锁的时候，偏向锁就会升级为轻量级锁，其他线程会通过自旋的形式尝试获取锁，线程不会阻塞，从而提高性能。

这是一种折中的方法，短时间的忙等，换取线程在用户态和内核态之间切换的开销。

**重量级锁**

轻量级锁的忙等是有限度的，如果锁竞争情况严重，某个达到最大自旋次数的线程，会将轻量级锁升级为重量级锁（依然是CAS修改锁标志位，但不修改持有锁的线程ID）。当后续线程尝试获取锁时，发现被占用的锁是重量级锁，则直接将自己挂起（而不是忙等），等待将来被唤醒。

**锁优化**

- 减小锁持有时间
- 减小锁粒度：比如说 ConcurrentHashMap 的实现
- 增大锁粒度(锁粗化)：比如说循环
- 使用CAS

### volatile

- 可见性：线程可见性。
- 有序性：Java遵循as-if-serial语义，即单线程执行程序时，即使发生重排序，程序的执行结果不能被改变。而 volatile 会禁止指令重排序，因此可以避免其他线程访问到一个未初始化的对象(分配内存，初始化对象，引用赋值给变量)。
- 不能保证原子性。

### synchronized

每个对象都是一个监视器锁(monitor)，当monitor被占用时就会处于锁定状态，线程执行monitorenter指令时尝试获取monitor的所有权：

- 如果monitor的进入数为0，则该线程进入monitor，然后将进入数设置为1，该线程即为monitor的所有者；
- 如果线程已经占有该monitor，只是重新进入，则进入monitor的进入数加1；
- 如果其他线程已经占用了monitor，则该线程进入阻塞状态，直到monitor的进入数为0，再重新尝试获取monitor的所有权；

monitorexit: 执行monitorexit的线程必须是锁对象所对应的monitor对象的所有者。指令执行时，monitor的进入数减1，如果减1后进入数为0，那线程退出monitor，不再是这个monitor的所有者。其他被这个monitor阻塞的线程可以尝试去获取这个monitor的所有权。发生异常时也会执行该指令。

其实 wait/notify 等方法也依赖于monitor对象，这就是为什么只有在同步的块或者方法中才能调用wait/notify等方法，否则会抛出java.lang.IllegalMonitorStateException的异常的原因。

- 原子性: synchronized 通过 monitorenter 和 monitorexit 指令来保证原子性。
- 可见性: synchronized 规定线程在加锁时清空工作内存→在主内存中拷贝最新变量的副本到工作内存→执行完代码→将更改后的共享变量的值刷新到主内存中→释放互斥锁。
- 有序性: synchronized 无法禁止指令重排序，所以不能保证有序性。不过还有一种说法是由于 synchronized 修饰的代码，同一时间只能被同一线程访问，那么也就是单线程执行的，从as-if-serial语义而言，即单线程执行程序时，即使发生重排序，程序的执行结果不能被改变，所以可以保证其有序性。

类别|synchronized|Lock
:-:|:-:|:-:
存在层次|Java的关键字，在jvm层面上实现|一个接口
锁的获取|阻塞等待|分情况而定，Lock有多个锁获取的方式，可以尝试获得锁，线程可以不用一直等待
锁的释放|1、以获取锁的线程执行完同步代码，释放锁 2、线程执行发生异常，jvm会让线程释放锁|在finally中必须释放锁，不然容易造成线程死锁
中断响应|只能等待锁的释放，不能响应中断|可以用interrupt来中断等待
公平性|非公平锁|公平和非公平都可
性能|竞争资源不激烈，两者的性能差不多|竞争资源非常激烈时Lock的性能要远远优于synchronized

### AQS

AQS是一种提供了原子式管理同步状态、阻塞和唤醒线程功能以及队列模型的框架。AQS核心思想是，如果被请求的共享资源空闲，那么就将当前请求资源的线程设置为有效的工作线程，将共享资源设置为锁定状态；如果共享资源被占用，就需要一定的阻塞等待唤醒机制来保证锁分配。这个机制主要用的是虚拟双向队列(FIFO)实现的，将暂时获取不到锁的线程加入到队列中，队列头节点不与任何线程关联，它是一个虚节点。

AQS使用一个Volatile的int类型的成员变量state来表示同步状态，通过内置的FIFO队列来完成资源获取的排队工作，通过CAS完成对State值的修改。可以通过修改State字段表示的同步状态来实现多线程的独占模式和共享模式。

为什么从后往前找？

节点入队并不是原子操作，也就是说，node.prev = pred; compareAndSetTail(pred, node) 这两个地方可以看作Tail入队的原子操作，但是此时pred.next = node;还没执行，如果这个时候执行了unparkSuccessor方法，就没办法从前往后找了，所以需要从后往前找。

### 工具类

- CountDownLatch: CountDownLatch的计数器只能使用一次，它一般用于某个线程等待若干个其他线程执行完任务之后，它才执行。
- CyclicBarrier: CyclicBarrier 的字面意思是回环栅栏，通过它可以实现让一组线程等待至某个状态之后再全部同时执行。叫做回环是因为当所有等待线程都被释放以后，CyclicBarrier可以使用reset方法重置。当调用await()方法之后，线程就处于barrier了。
- Semaphore: Semaphore翻译成字面意思为信号量，Semaphore可以控制同时访问的线程个数，通过 acquire() 获取一个许可，如果没有就等待，而 release() 释放一个许可。Semaphore其实和锁有点类似，它一般用于控制对某组资源的访问权限。

### 线程池

![工作流程](https://ljd1996.github.io/2019/10/21/Java%E5%B9%B6%E5%8F%91/%E7%BA%BF%E7%A8%8B%E6%B1%A0%E5%B7%A5%E4%BD%9C%E6%B5%81%E7%A8%8B.png)

![](https://ljd1996.github.io/2019/10/21/Java%E5%B9%B6%E5%8F%91/%E7%BA%BF%E7%A8%8B%E6%B1%A0%E7%8A%B6%E6%80%81.png)

- RejectedExecutionHandler: 拒绝策略，是指将任务添加到线程池中时，线程池拒绝该任务所采取的相应策略。抛异常或丢弃任务等。
- keepAliveTime: 当线程空闲时间达到keepAliveTime，该线程会退出。默认情况下，只有当线程池中的线程数大于corePoolSize时，keepAliveTime才会起作用，除非设置了allowCoreThreadTimeOut方法。线程执行时，调用 runWorker 方法，这里面会调用getTask获取任务：

```Java
private Runnable getTask() {
    boolean timed = allowCoreThreadTimeOut || wc > corePoolSize;
    Runnable r = timed ?
        // 从任务队列里取任务, timeout 为 keepAliveTime。即线程空闲时间达到keepAliveTime则返回空任务，线程没任务执行就退出了
        workQueue.poll(keepAliveTime, TimeUnit.NANOSECONDS) :
        // 默认情况下核心线程一直存活，因为这里阻塞了
        workQueue.take();
}
```

阻塞队列可选值：

- ArrayBlockingQueue: 可以限定队列的长度；如果总线程数到了maximumPoolSize且队列满了则发生错误；
- LinkedBlockingQueue: 队列长度没有限制，即所有超过核心线程数的任务都将被添加到队列中；
- SynchronousQueue: SynchronousQueue是一个没有数据缓冲的BlockingQueue(队列只能存储一个元素)，生产者线程对其的插入操作put必须等待消费者的移除操作take，反过来也一样，消费者移除数据操作必须等待生产者的插入。

**实现优先级**

可比较的 Runnable 加上优先级阻塞队列 PriorityBlockingQueue.

```Java
public class PrioritizedRunnable implements Runnable, Comparable<PrioritizedRunnable> {}
ThreadPoolExecutor executor = new ThreadPoolExecutor(..., new PriorityBlockingQueue<Runnable>(), ...);
```

**submit&execute**

- execute() 参数 Runnable ；submit() 参数 (Runnable) 或 (Runnable 和 结果 T) 或 (Callable)
- execute() 没有返回值；而 submit() 有返回值
- submit() 的返回值 Future 调用get方法时，可以捕获处理异常；execute()只有通过ThreadFactory主动设置线程的异常处理类才能感知到提交的线程中的异常信息。

```Java
public interface ThreadFactory {
    Thread newThread(Runnable r);
}
```

对于 execute 方法可以给 newThread 中创建的 Thread 对象设置UncaughtExceptionHandler。而 submit 不能这样，因为它没有抛出异常而是把保存起来在 get 时候才处理。

**关闭线程池**

通过中断机制实现：

- `void shutdown()`: 线程池队列中的任务会执行，无法提交新的任务，该方法不会等待执行的任务执行完成，可以使用 awaitTermination 实现这个目的。
- `List<Runnable> shutdownNow()`: 试图关闭正在执行的任务(任务需要处理中断)，不会执行已经提交到队列但还没执行的任务，返回等待执行的任务列表，同时此方法不会等待那些正在执行的任务执行完，等待执行的任务会从线程池队列移除。

**SingleThreadExecutor**

创建一个单线程化的线程池，它只会用唯一的工作线程来执行任务，保证所有任务按照指定顺序(FIFO, LIFO, 优先级)执行。

```java
public static ExecutorService newSingleThreadExecutor(){
    return new ThreadPoolExecutor(1, 1, 0L, TimeUnit.MILLISECONDS, new LinkedBlockingQueue<Runnable>());
}
```

**FixedThreadPool**

创建一个定长线程池，可控制线程最大并发数，超出的线程会在队列中等待。

```java
public static ExecutorService newFixedThreadPool(int nThreads){
    return new ThreadPoolExecutor(nThreads, nThreads, 0L, TimeUnit.MILLISECONDS, new LinkedBlockingQueue<Runnable>());
}
```

**CachedThreadPool**

SynchronousQueue 入队的任务需要一直等待直到有线程取队列中的元素。核心线程数是0，意味着所有任务会先入队列；最大线程数是Integer.MAX_VALUE，可以认为线程数量是没有限制的。KeepAlive时间被设置成60秒，意味着在没有任务的时候线程等待60秒以后退出。CachedThreadPool适用于执行很多的短期异步任务的小程序。

```java
public static ExecutorService newCachedThreadPool(){
    return new ThreadPoolExecutor(0, Integer.MAX_VALUE, 60L, TimeUnit.SECONDS, new SynchronousQueue<Runnable>());
}
```

**ScheduledThreadPool**

创建一个定长线程池，支持定时及周期性任务执行.

```java
public ScheduledThreadPoolExecutor(int corePoolSize) {
    super(corePoolSize, Integer.MAX_VALUE, DEFAULT_KEEPALIVE_MILLIS, MILLISECONDS, new DelayedWorkQueue());
}

ScheduledExecutorService scheduledThreadPool = Executors.newScheduledThreadPool(5);
scheduledThreadPool.schedule(new Runnable() {
    @Override
    public void run() {
        // ...
    }
}, 3, TimeUnit.SECONDS);
```

Executors各个方法的弊端，因此可以直接使用 ThreadPoolExecutor 构造方法创建线程池：

- newFixedThreadPool 和 newSingleThreadExecutor: 主要问题是堆积的请求处理队列可能会耗费非常大的内存，甚至OOM。
- newCachedThreadPool 和 newScheduledThreadPool: 主要问题是线程数最大数是Integer.MAX_VALUE，可能会创建数量非常多的线程，甚至OOM。

## 泛型

逆变与协变用来描述类型转换后的继承关系，定义：如果A、B表示类型，f(⋅)表示类型转换，≤表示继承关系；

- f(⋅)是逆变（contravariant）的，当A≤B时有f(B)≤f(A)成立；
- f(⋅)是协变（covariant）的，当A≤B时有f(A)≤f(B)成立；
- f(⋅)是不变（invariant）的，当A≤B时上述两个式子均不成立，即f(A)与f(B)相互之间没有继承关系。

**OE协IS逆**

泛型的pecs原则：

- `Producer Extends` – 如果你需要一个只读List，用它来produce T，那么使用<? extends T>。
- `Consumer Super` – 如果你需要一个只写List，用它来consume T，那么使用<? super T>。

`public static <T> void copy(List<? super T> dest, List<? extends T> src)`

*Java泛型*

对于任意两个不同的类型 Type1 和 Type2，不论它们之间具有什么关系，给定泛型类 `G<T>`，`G<Type1>` 和 `G<Type2>` 都是没有关系的，即 Java 中泛型是不变的，而数组是协变的：

```Java
public static void main(String[] args) {
    // 编译报错
    ArrayList<Number> list = new ArrayList<Integer>();;

    // 可以正常通过编译，正常使用
    Number[] arr = new Integer[]{1, 2};
}
```

在java泛型中引入了`?`符号来支持协变和逆变：

- `? extends T`(上边界通配符)实现协变关系，表示`?`是继承自`T`的任意子类型。
- `? super T`(下边界通配符)实现逆变关系，表示`?`是`T`的任意父类型。
- `?`的默认实现是`? extends Object`，表示`?`是继承自Object的任意类型。

如下所示：

```Java
List<? extends Number> list1 = new ArrayList<Integer>();
List<? super Integer> list2 = new ArrayList<Number>();
```

*Kotlin泛型*

**out(协变)**

类似 Java 的 `? extends T`：

```Kotlin
interface Production<out T> {
    fun produce(): T
}
```

**in(逆变)**

类似 Java 的 `? super T`：

```Kotlin
interface Consumer<in T> {
    fun consume(item: T)
}
```

## Fragment生命周期

![生命周期](https://ljd1996.github.io/2018/07/04/Android%E5%AD%A6%E4%B9%A0%E7%AC%94%E8%AE%B0/Fragment%E7%94%9F%E5%91%BD%E5%91%A8%E6%9C%9F.png)

- 点击 add 添加第一个 Fragment: `onAttach-1 -> onCreate-1 -> onCreateView-1 -> onActivityCreated-1 -> onStart-1 -> onResume-1`, 接着点击 remove 移除第一个 Fragment: `onPause-1 -> onStop-1 -> onDestroyView-1 -> onDestroy-1 -> onDetach-1`。
- 点击 add 添加第一个 Fragment, 然后点击 show 和 hide 显示或隐藏该 Fragment，生命周期没变化，只有 onHiddenChanged 被回调了。
- 点击 add 添加第一个 Fragment, 然后点击 detach: `onPause-1 -> onStop-1 -> onDestroyView-1`, 接着点击 attach: `onCreateView-1 -> onActivityCreated-1 -> onStart-1 -> onResume-1`。
- 点击 add 添加三个 Fragment, 然后点击 replace: `onAttach-1 -> onCreate-1 -> onPause-3 -> ... -> onDetach-3 -> onPause-2 -> ... -> onDetach-2 -> onPause-1 -> ... -> onDetach-1 -> onCreateView-1 -> ... -> onResume-1`。
- Fragment必须有一个无参public的构造函数，否则在数据恢复的时候，会报crash。

## 动画原理

- 动画分类：View动画(补间动画)，帧动画，属性动画
- View动画：绘制子view都会先对画布状态进行保存save()，绘制完后，又会恢复restore()，所以一个view的绘制不会影响另外一个子view的绘制，但如果该view是ViewGroup，会影响到其所有的子view的绘制。动画发生时会自上而下重绘，重绘ViewGroup导致了绘制子View，子view绘制，只是变换了自己所在的画布的坐标系，其实属性没有改变。Android动画就是通过父view来不断调整子view的画布canvas坐标系来实现的，所以补间动画其实只是调整了子view画布canvas的坐标系，其实并没有修改任何属性，不会对 View 的 Measure 和 Layout 过程有影响，所以只能在原位置才能处理触摸事件。
- 属性动画：Choreographer 会向底层注册监听 Vsync 信号，当接收到 Vsync 信号后，开始处理 CALLBACK_ANIMATION 类型的事件，遍历动画列表来处理每个动画在当前帧的内容，处理完成后如果列表还存在未结束的动画则接着注册下一个 Vsync 信号，循环往复，相关原理参考 Android图形系统综述(干货篇)。在处理每一帧动画的过程中，会通过插值器和估值器来得到最终的动画数值，然后将其应用到 View 的对应属性上(setX等)，本质还是会走 View 的相关绘制方法。

## Handler

**Handler.Callback 有优先处理消息的权利**，当某条消息被 Callback 拦截后(即返回true)，则不会调用 Handler.handleMessage(msg) 方法。由此可以通过给 Handler 设置 mCallback 对象(可以通过反射等手段)来达到拦截该 Handler 对象里的消息的目的。如处理 SharedPreferences apply ANR 的时候便用到了这个方法。

**IdleHanlder**

返回false表示执行过一次后会移除，返回true表示一直keep不移除，每次消息队列空闲后都会执行。

**管道与eventfd(Android 6)--epoll机制(一个/两个(读与写)文件描述符)**

- nativeInit：通过 epoll_create 创建 epoll 对象，然后调用 epoll_ctl 添加 mWakeEventFd 为要监听的文件描述符。
- nativePollOnce：通过调用 epoll_wait 方法，当前线程进入休眠，等待被唤醒。
- nativeWake：关键逻辑是对 mWakeEventFd 发起写入操作，从而唤醒 nativePollOnce 中通过 epoll_wait 进入休眠的线程

在 Looper 中单独监控一个 mWakeEventFd 描述符为什么需要用到 epoll 呢，使用 recvform 这样的同步阻塞 IO 就行了呢？实际上 Looper 的功能是强大的，它提供了 addfd 的方法，外部可调用该方法动态添加需要监控的描述符与回调，Choreographer 中就是通过该方法监控 VSYNC 事件的。

所以 Native 层的 Looper 具有跨进程的能力？

```Java
private static void prepare(boolean quitAllowed) {
    if (sThreadLocal.get() != null) {
        throw new RuntimeException("Only one Looper may be created per thread");
    }
    sThreadLocal.set(new Looper(quitAllowed));
}

// MessageQueue
// next
for (;;) {
    // 本地方法, 释放CPU资源，-1表示一直等待
    nativePollOnce(ptr, nextPollTimeoutMillis);
    // ...
}

// enqueueMessage
nativeWake(mPtr);
```

同步屏障

发生内存泄漏的原因：非静态内部类或者匿名内部类默认持有外部类的引用，当通过 handler.sendMessage 方法发送消息时，Message 被发送到 Handler 中的 MessageQueue 里面，也就是 Looper 里面的 mQueue 队列，Message 如有延迟处理则会留在 MessageQueue 里面，而 Message 持有 mHandler 的引用，Handler 可能持有外部 Activity 的引用。主线程的 Looper 对象生命周期和应用程序生命周期一样长。因此不会回收已被销毁的 Activity 对象，而 GCRoot 是 Looper.sThreadLocal 对象。

解决方案：清空Message；弱引用+静态内部类

## 四大组件等原理

- Application: https://ljd1996.github.io/2019/12/16/Android-Application/#%E6%80%BB%E7%BB%93
- Activity: https://ljd1996.github.io/2020/03/18/Android-Activity%E5%8E%9F%E7%90%86/#%E6%80%BB%E7%BB%93
- Service: https://ljd1996.github.io/2020/06/12/Android-Service%E5%8E%9F%E7%90%86/#%E6%80%BB%E7%BB%93。Service 的耗时操作尽量继承 IntentService 而不是直接继承 Service。IntentService 在 onStartCommand 方法内部会开启一个 HandlerThread 线程处理 onStartCommand 传入的 Intent 消息，处理完毕再通过 stopSelf 方法结束自己。
- 广播: https://ljd1996.github.io/2020/08/18/Android-Broadcast%E6%9C%BA%E5%88%B6%E5%8E%9F%E7%90%86/#%E6%80%BB%E7%BB%93, https://ljd1996.github.io/2020/08/18/Android-Broadcast%E6%9C%BA%E5%88%B6%E5%8E%9F%E7%90%86/#LocalBroadcastManager。并行和串行广播。
- ContentProvider: https://ljd1996.github.io/2020/08/20/Android-ContentProvider%E5%8E%9F%E7%90%86/#%E6%80%BB%E7%BB%93

Activity启动方式：

**standard**

standard 是 Activity 默认的启动模式。在 standard 模式下，每启动一个 Activity 都会创建一个新的实例进入任务栈栈顶。

**singleTop**

singleTop 模式与 standard 类似，不同的是当启动的 Activity 已经位于栈顶时，则直接使用它不创建新的实例，此时栈顶的 Activity 实例会调 onNewIntent 方法。如果启动的 Activity 没有位于栈顶时，则创建一个新的实例位于栈顶。

**singleTask**

当 Activity 的启动模式指定为 singleTask，每次启动该 Activity 时，系统首先会检查栈中是否存在该 Activity 的实例，如果发现已经存在则直接使用该实例，此时栈顶的 Activity 实例会调 onNewIntent 方法，并将当前 Activity 之上的所有 Activity 出栈，如果没有发现则创建一个新的实例。

**singleInstance**

在程序开发过程中，如果需要 Activity 在整个系统中都只有一个实例，这时就需要用到 singleInstance 模式。指定为 singleInstance 模式的 Activity 会启动一个新的任务栈来管理这个 Activity。

singleInstance模式加载Activity时，无论从哪个任务栈中启动该Activity，只会创建一个Activity实例，并且会使用一个全新的任务栈来装载该Activity实例。采用这种模式启动Activity会分为一下两种情况：

- 如果要启动的Activity不存在，系统会创建一个新的任务栈，在创建该Activity的实例，并把该Activity加入栈顶.
- 如果要启动的Activity已经存在，无论位于哪个应用程序或者哪个任务栈中，系统都会把该Activity所在的任务栈转到前台，从而使该Activity显示出来。

## JetPack&MVVM

- https://ljd1996.github.io/2018/10/13/Android%E8%AE%BE%E8%AE%A1%E6%9E%B6%E6%9E%84%E7%AC%94%E8%AE%B0/
- https://ljd1996.github.io/2020/06/09/Android-Jetpack%E7%BB%84%E4%BB%B6%E6%A6%82%E8%BF%B0/

### 原理图

![原理](https://ljd1996.github.io/2020/06/09/Android-Jetpack%E7%BB%84%E4%BB%B6%E6%A6%82%E8%BF%B0/Android-Jetpack%E7%BB%84%E4%BB%B6.png)

DataBinding原理：代码生成(注解处理器和gradle)，双向绑定和观察者模式。

```xml
<!-- 单向绑定 -->
android:text="@{title}"
<!-- 双向绑定 -->
android:text="@={text}"
```

### ViewModel数据保存

当 Activity 因旋转发生改变时，系统会重新创建一个新的 Activity 实例，那旧 Activity 中的 ViewModel 是如何传递给新的 Activity 的呢？首先了解一下数据恢复的几种常见方式：

**onSaveInstanceState 与 onRestoreInstanceState**

当 Activity 开始停止时，系统会调用 onSaveInstanceState() 方法将状态信息保存到 Bundle 中。重建先前被销毁的 Activity 后，可以从系统传递给 Activity 的 Bundle 中恢复保存的实例状态。onCreate() 和 onRestoreInstanceState() 回调方法均会收到包含实例状态信息的相同 Bundle。

**Fragment.setRetainInstance**

当配置发生改变时，Fragment 会随着宿主 Activity 销毁与重建。在调用 Fragment.setRetainInstance(true) 方法时，系统允许 Fragment 绕开销毁-重建的过程：

- 使用该方法后，不会调用 Fragment 的 onDestory() 方法，但仍然会调用 onDetach() 方法。
- 使用该方法后，不会调用 Fragment 的 onCreate(Bundle) 方法。
- 使用该方法后，Fragment 的 onAttach(Activity) 与 onActivityCreated(Bundle) 方法仍然会被调用。

**onRetainNonConfigurationInstance 与 getLastNonConfigurationInstance**

在 Activity 中提供了 onRetainNonConfigurationInstance 方法用于处理配置发生改变时数据的保存。随后在重新创建的 Activity 中调用 getLastNonConfigurationInstance 获取上次保存的数据。我们不能直接重写上述方法，如果想在 Activity 中自定义想要恢复的数据，需要调用上述两个方法的内部方法: `onRetainCustomNonConfigurationInstance(), getLastCustomNonConfigurationInstance()`.

**几种数据恢复方式的总结**

![数据恢复](https://p6-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/94065a7d587d45019e39638aac68ddcc~tplv-k3u1fbpfcp-watermark.image)

**ViewModel的恢复**

Google 在 Androidx 版本的 Activity 源码中重写了 onRetainNonConfigurationInstance 逻辑：

```Java
// androidx.activity.ComponentActivity
public final Object onRetainNonConfigurationInstance() {
    Object custom = onRetainCustomNonConfigurationInstance();

    ViewModelStore viewModelStore = mViewModelStore;
    if (viewModelStore == null) {
        NonConfigurationInstances nc = (NonConfigurationInstances) getLastNonConfigurationInstance();
        if (nc != null) {
            viewModelStore = nc.viewModelStore;
        }
    }

    if (viewModelStore == null && custom == null) {
        return null;
    }
    // 将 ViewModel 存储在 NonConfigurationInstances 对象中
    NonConfigurationInstances nci = new NonConfigurationInstances();
    nci.custom = custom;
    nci.viewModelStore = viewModelStore;
    return nci;
}
```

然后当新的 Activity 重新创建并调用 ViewModelProviders.of(this).get(xxxModel.class) 时又会在 getViewModelStore() 方法中获取老 Activity 保存的 ViewModelStore：

```Java
// androidx.activity.ComponentActivity
public ViewModelStore getViewModelStore() {
    if (getApplication() == null) {
        throw new IllegalStateException("...");
    }
    if (mViewModelStore == null) {
        NonConfigurationInstances nc = (NonConfigurationInstances) getLastNonConfigurationInstance();
        if (nc != null) {
            mViewModelStore = nc.viewModelStore;
        }
        if (mViewModelStore == null) {
            mViewModelStore = new ViewModelStore();
        }
    }
    return mViewModelStore;
}
```

因此在屏幕旋转后，ViewModel 保存的数据可以被恢复。

**面试：ViewModel在Activity初始化与在Fragment中初始化，有什么区别？**

另外 ViewModel 在 Fragment 中不会因配置改变而销毁的原因其实是因为其声明的 ViewModel 是存储在 FragmentManagerViewModel 中的，而 FragmentManagerViewModel 是存储在宿主 Activity 中的 ViewModelStore 中，又因 Activity 中 ViewModelStore不会因配置改变而销毁，故 Fragment 中 ViewModel 也不会因配置改变而销毁。

```Java
// androidx.fragment.app.Fragment implements ViewModelStoreOwner
public ViewModelStore getViewModelStore() {
    if (mFragmentManager == null) {
        throw new IllegalStateException("Can't access ViewModels from detached fragment");
    }
    return mFragmentManager.getViewModelStore(this);
}
```

**ViewModel能在Fragment中共享的原理**

假如想在 FragmentB 获取 FragmentA 中的数据，那么只有在 Activity 中的 ViewModelStore 下添加 ViewModel 才能在不同 Fragment 中获取相同的数据。这也是为什么在 Fragment 中使用共享的 ViewModel 时，我们要在调用 ViewModelProvider.of() 创建 ViewModel 时传入 getActivity() 的原因。

### Compose

Jetpack Compose 是一个用于构建原生 Android UI 的工具包，它基于声明式的编程模型，因此可以简单地描述 UI 的外观，而 Compose 则负责其余的工作。当状态发生改变时，UI 将自动更新。由于 Compose 基于 Kotlin 构建，因此可以与 Java 互操作，并且可以直接访问所有 Android 和 Jetpack API。它与现有的 UI 工具包也是完全兼容的，因此可以混合原来的 View 和现在新的 View，并且从一开始就使用 Material 和动画进行设计。

- 声明式UI：所谓声明式 UI，指的就是你只需要把界面给「声明」出来，而不需要手动更新。当我们将界面状态通过变量传递给 Compose 组件时，Compose 里的界面元素会对依赖的数据自动进行订阅，这样数据改变了，界面马上就跟着变。DataBinding 并不能做到声明式 UI，它是一种数据绑定。
- 去掉了xml布局：性能。

## SharedPreferences

SP 实例化时会将 xml 文件中的数据放入内存中的 mMap 中，这样以后的每次读数据都是从这个 Map 中读取，而不需要每次都读文件。然而当 xml 中数据量比较大时，可能会产生高内存占用的风险，然而实际上，如果 SP 中保存的只是一些基础类型数据如 int, boolean 等，则很难有这么大的数据量，而如果存储的是一些复杂数据序列化后的字符串，当然容易占用过高的内存，但这也违背了 SharedPreferences 设计的初衷 – 轻量级存储，这种大容量的数据本身就不应该用 SP 来持久化！

读操作：

- 由于获取SP时会将文件加载到 map 中，读文件发生在子线程里，持有 mLock 锁。读操作开始时会通过 mLock.wait 等待读文件完成，否则会一直阻塞当前线程。

写操作：

- 当每次调用 putXXX 时，都是将数据存入到内存里的 Map 中，等到调用 apply 或 commit 的时候，才会将 Map 中的数据持久化到 xml 中。另外，如果开发者只调用 putXXX 方法往 Map 中存入数据，而没有调用 apply/commit 方法持久化，为了防止 Map 中的数据被 getXXX 方法获取，设计者在 Editor 类中也使用了一个 Map 对象来存储这些 putXXX 存入的值，直到 apply/commit 被调用后，才将 Editor 中的 Map 合入 SP 中的 Map, 然后持久化。

备份：

- SharedPreferences 写操作执行之前会对文件进行备份(.bak)，当写操作执行成功后会删除这个 bak 文件，反之若发生异常，则在下次实例化 SP 时会检查是否存在 bak 文件，若存在则直接将备份文件重命名为原文件。

多进程：

- 文件锁：java.nio.channels.FileLock 可以获取文件指定部分的锁(独占或共享)。读文件时使用共享锁，写文件时使用独占锁。参考 https://blog.csdn.net/qq_27512671/article/details/101445642 ；
- 使用 ContentProvider 实现 SharedPreferences 跨进程共享数据，可以用 ContentProvider 的 update 或 insert 方法实现 putXXX 方法，用 delete 实现 clean 和 remove 方法，用 getType 或者 query 实现 get 和 getAll 方法；

ANR：

参考 https://ljd1996.github.io/2020/10/29/Android-SharedPreferences%E6%BA%90%E7%A0%81%E8%A7%A3%E8%AF%BB/#apply%E5%BC%95%E8%B5%B7%E7%9A%84ANR, Sp在apply时，添加了一个Runnable任务到QueuedWork的Finishers中，这个任务代码是 writtenToDiskLatch.await(), 即等待写操作完成，否则阻塞当前线程，正常来说在写操作完成后会将 writtenToDiskLatch countDown 解锁，不会ANR。然而在 Activity.onPause, Activity.onStop 等场景里会执行Finishers中的任务，这样如果写操作未完成，则会阻塞主线程。解决办法：在此之前清除Finishers中的任务，需要反射拦截ActivityThread中的mH(Handler对象)的消息。

## AOP-IOC

- AOP（Aspect Oriented Programming）：面向切面编程，AOP的好处就是你只需要干你的正事，其它事情别人帮你干。
- IOC（Inverse of Control）：控制反转，也可以称为依赖倒置（DI-Dependency Injection）。依赖：从程序的角度看，就是比如A要调用B的方法，那么A就依赖于B。
倒置：因为A必须要有B，才可以调用B，如果不倒置，就需要A主动获取B的实例（即new）。所以，不倒置，意味着A要主动获取B，才能使用B。倒置就是A要调用B的话，A并不需要主动获取B，而是由其它人自动将B送上门来。

手段：

- 动态代理
- APT(Annotation Processing Tool)是一种编译期注解处理技术。
- AspectJ就是一种编译器，它在Java编译器的基础上增加了关键字识别和编译方法。因此，AspectJ可以编译Java代码。它还提供了Aspect程序。在编译期间，将开发者编写的Aspect程序织入到目标程序中，扩展目标程序的功能。开发者可以通过编写AspectJ程序实现AOP功能。
- Transform&Javassist

## WebView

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

## 性能优化

### 工具

**System Trace**

- Systrace(命令或开发者选项) 和 Perfetto(Android 10)
- Trace.beginSection("function")/Trace.endSection()

**CPU Profiler**

- Debug.startMethodTracing("sample")/Debug.stopMethodTracing()生成.trace文件

**Memory Profiler**

- 内存泄露和内存抖动

**Layout Inspector**

- 替代 Hierarchy Viewer(已废弃) 的功能。

**Leakcanary**

Leakcanary 工作原理：借助 ReferenceQueue

1. 监听 Activity 的生命周期。
2. 在 onDestory 的时候，创建对应的 Actitity 的 Refrence 和相应的 ReferenceQueue，启动后台进程去检测。
3. 一段时间后，从 ReferenceQueue(阻塞获取lock.wait知道新元素入队列) 中读取，如果有这个 Actitity 的 Refrence，那么说明这个 Activity 的 Refrence 已经被回收，但是如果 ReferenceQueue 没有这个 Actitity 的 Refrence 那就说明出现了内存泄漏。
4. dump 出 hprof 文件，找到泄漏路径。

### 布局与绘制优化

页面卡顿的根本原因:

- 绘制任务过于复杂，使得绘制一帧的时间过长。
- 主线程太忙碌，使得没有及时处理 Vsync 信号到来后的绘制任务。

**屏幕适配**

- dp(dip)：设备独立像素，在不同的像素密度的设备上会自动适配，规定在 160dpi 的设备上 1 dp = 1 px。
- dpi: dots per inch，对角线每英寸的像素点的个数。
- 计算公式：px = dp * (dpi/160) = dp * density。
- 使用 sp 作为字体大小单位时会随着系统的字体大小改变，而 dp 则不会，因此建议字体大小的数值使用 sp 作为单位。

根据屏幕的宽/高度动态调整设备的 density 值(每 dp 的像素数)，强行把所有不同尺寸分辨率的手机的 dp 值改成一个统一的值，对应公式：`density = 设备屏幕宽度(像素) / 设计图宽度(dp)`。

**布局优化**

- 善于使用 ConstraintLayout 减少层级: https://ljd1996.github.io/2018/07/04/Android%E5%AD%A6%E4%B9%A0%E7%AC%94%E8%AE%B0/#ConstraintLayout
- 使用 merge 标签
- ViewStub：只有通过调用 ViewStub.setVisibility 方法或者 ViewStub.inflate 方法才会将其指向的布局文件加载出来，从而达到延迟加载的效果。
- include 标签
- 避免过度绘制

**卡顿监控方案**

- Choreographer.getInstance().postFrameCallback()监听帧率
- Looper 循环消息时，会通过 Printer 输出特定格式的消息，因此可以给主线程的 Looper 设置一个自定义的 Printer 对象用来监听每个消息的处理时长。如果发现有卡顿后再收集调用栈，则调用栈信息可能不准确，因为此时卡顿代码可能已经执行完成了，此刻搜集到的信息可能不是卡顿发生的关键信息。就像 OOM 一样，它是一个随时都有可能发生的。所以我们需要高频率的收集日志信息，高频率的收集对后端有一定的压力，而我们高频收集的信息有很大一部分也是重复的，所以就需要日志去重操作。

### Apk体积优化

- classes.dex优化
- res资源优化
- assets优化
- lib优化
- Android App Bundle

### 内存优化

**内存泄漏**

- 资源型对象使用完毕要关闭，如 Cursor 等
- 注册对象需要解注册
- 容器中的对象未清理
- [Android-WebView内存泄漏](https://ljd1996.github.io/2020/12/01/Android-WebView%E7%AC%94%E8%AE%B0/#%E5%86%85%E5%AD%98%E6%B3%84%E6%BC%8F)
- 尽量避免把 Activity 等组件的 Context 上下文作为参数传递，如传给单例等
- 非静态内部类和匿名内部类会持有外部 Activity 等的引用
- handler.postDelayed() 问题：1. 如果开启的线程需要传入参数，则可以使用弱引用；2. 销毁时记得清除队列 – removeCallbacksAndMessages()

**内存抖动**

内存抖动一般指的是在很短的时间内发生了多次的内存分配与释放，系统在垃圾回收上花费过多的时间和性能。内存抖动可以说明在给定时间内出现的已分配临时对象的数量过多，从而迫使垃圾回收事件发生。

**内存优化**

- 尽量少用 + 来拼接字符串
- 能使用基础类型的(int)避免使用装箱类型(Integer)
- 内存复用：对象池等
- 使用合适的数据结构: HashMap vs ArrayMap vs SparseArray 等
- 谨慎使用外部库
- 针对序列化数据使用精简版 Protobuf，它是 Google 设计的一种无关乎语言和平台，并且可扩展的机制，用于对结构化数据进行序列化。该机制与 XML 类似，但更小、更快也更简单。
- 枚举会比静态常量多占用内存，也可以使用注解替代枚举

**Bitmap**

- 编码格式
- 采样
- 复用：可以使用 inBitmap 复用 Bitmap 内存: BitmapFactory.Options.inBitmap = Bitmap。图像解码时，会尝试复用该设置的 inBitmap 内存

### 启动优化

冷启动的流程简要如下：

- 启动 App，加载空白的 StartingWindow 页面。
- Zygote 创建 App 进程，接着启动主线程。
- 创建 Application 实例并执行相关回调方法。
- 创建 Activity 实例并执行相关回调方法。
- 加载布局，绘制视图。

在 Application 和 Activity 的生命周期阶段，避免做耗时任务。另外可以从绘制的角度考虑，提供的启动页 Activity 布局越简单则绘制越快，用户看到视图第一帧的耗时就越小。

**启动耗时检测**

- adb shell am start -W $pkg/$activity
- CPU Profiler + Debug
- Systrace + Trace
- 上报

**StartingWindow**

通过 windowBackground 属性控制 StartingWindow 的背景。

### ANR

**原因**

AMS 和 WMS 会检测App的响应时间，如果App在特定时间无法响应屏幕触摸或键盘输入时间，或者特定事件(生命周期等)没有处理完毕，就会出现ANR。

ANR 一般有以下几种类型：

- KeyDispatchTimeout: input 事件在 5s 内没有处理完成, logcat 关键字: `Input dispatching timed out`。
- BroadcastTimeout: 前台广播 onReceiver 在 10S 内没有处理完成，后台广播 onReceiver 在 60s 内没有处理完成, logcat 关键字: `Timeout of broadcast BroadcastRecord`。
- ServiceTimeout: 前台服务 onCreate, onStart, onBind 等生命周期在20s内没有处理完成，后台服务 onCreate, onStart, onBind 等生命周期在 200s 内没有处理完成, logcat 关键字: `Timeout executing service`。
- ContentProviderTimeout: ContentProvider 在 10s 内没有处理完成, logcat 关键字: `timeout publishing content providers`。

发生 ANR 后在日志中搜索关键字 `ANR` 可以看到如下日志：

```shell
2021-03-12 19:52:42.224 2092-2171/? E/ActivityManager: ANR in com.hearing.demo (com.hearing.demo/.MainActivity)
    PID: 14354
    Reason: Input dispatching timed out (com.hearing.demo/com.hearing.demo.MainActivity, Waiting to send non-key event because the touched window has not finished processing certain input events that were delivered to it over 500.0ms ago.  Wait queue length: 8.  Wait queue head age: 9363.1ms.)
    Load: 2.42 / 2.41 / 2.16
```

从上面可以看到发生 ANR 的时间，进程及 ANR 类型，由此可以根据进程过滤一下日志，然后由于该类型是 KeyDispatchTimeout, 所以可以重点看一下 5s 前有没有关键信息。

最关键的解决办法是从 `/data/anr/` 下 pull 出 anr 相关的日志文件，里面有 ANR 发生的堆栈信息。

在确定了大概位置后还可以通过 CPU Profile 工具查看具体方法的执行时长。

### OOM

Android App 的每个进程有一个最大内存限制，如果申请的内存资源(只有Java heap受这个限制, Native heap 不受限制)超过这个限制，系统就会抛出 OOM 错误。Java heap 占用过多整体来说可以分为两类：

- 大内存对象。
- 内存泄漏。

![OOM原因](https://ljd1996.github.io/2021/03/12/Android-OOM%E5%88%86%E6%9E%90/OOM%E5%8E%9F%E5%9B%A0.png)

**堆内存不足**

对于堆内存不足导致的OOM问题，发生Crash时的堆栈信息往往只是“压死骆驼的最后一根稻草”，并不能有效定位到问题。

堆内存分配失败，通常说明进程中大部分的内存已经被占用了，且不能被垃圾回收器回收，一般来说此时内存占用都存在一些问题，例如内存泄漏等。要想定位到问题所在，就需要知道进程中的内存都被哪些对象占用，以及这些对象的引用链路。而这些信息都可以在Java内存快照文件中得到，调用 `Debug.dumpHprofData(String fileName)` 函数就可以得到当前进程的Java内存快照文件（即HPROF文件）。

具体线上怎么处理的参考美团的 [Probe(不开源)](https://tech.meituan.com/2019/11/14/crash-oom-probe-practice.html) 和微信的 [Matrix(开源)](https://github.com/Tencent/matrix)。主要是 hprof 文件的裁剪，Matrix 是基于 LeakCanary 上进行二次开发，所以监控原理基本是一致的。

**线程数超出限制**

通过 `Thread.getAllStackTraces()` 可以得到进程中的所有线程以及对应的堆栈信息。

一般来说，当进程中线程数异常增多时，都是某一类线程被大量的重复创建。所以我们只需要定位到这类线程的创建时机，就能知道问题所在。如果线程是有自定义名称的，那么直接就可以在代码中搜索到创建线程的位置，从而定位问题，如果线程创建时没有指定名称，那么就需要通过该线程的堆栈信息来辅助定位。

一般来说建议使用线程池。

**FD数超出限制**

在后台启动一个线程，每隔1s读取一次当前进程创建的FD数量，当检测到FD数量达到阈值时（FD最大限制的95%），读取当前进程的所有FD信息归并后上报。

在 `/proc/pid/limits` 描述着 Linux 系统对对应进程的限制，其中Max open files就代表可创建FD的最大数目。进程中创建的FD记录在 `/proc/pid/fd` 中，通过遍历它可以得到 FD 的信息。

## IPC机制

- ContentProvider
- BroadcastReceiver
- Socket
- Binder(Messenger, AIDL)
- ContentProvider&Binder: https://ljd1996.github.io/2020/01/06/Android-IPC%E6%9C%BA%E5%88%B6/#ContentProvider-amp-Binder

## Binder

https://ljd1996.github.io/categories/Android/Binder/

### Binder驱动

- binder_init：初始化字符设备；
- binder_open：打开Binder驱动设备，获取驱动的文件描述符(Linux万物皆文件)；
- binder_mmap：在内核分配一块内存；
- binder_ioctl：执行相应的ioctl操作；

ioctl相关命令：

**BINDER_WRITE_READ**

- 首先，把用户空间数据ubuf拷贝到内核空间bwr；
- 当bwr写缓存有数据，则执行binder_thread_write；当写失败则将bwr数据写回用户空间并退出；
- 当bwr读缓存有数据，则执行binder_thread_read；当读失败则再将bwr数据写回用户空间并退出；
- 最后，把内核数据bwr拷贝到用户空间ubuf。

**BINDER_VERSION**

Binder驱动版本：分别在内核空间和用户空间的版本。

Binder内存机制：

虚拟进程地址空间(用户空间)和虚拟内核地址空间(内核空间)都映射到同一块物理内存空间。当Client端与Server端发送数据时，Client（作为数据发送端）先从自己的进程空间把IPC通信数据copy_from_user拷贝到内核空间，而Server端（作为数据接收端）与内核共享数据，不再需要拷贝数据，而是通过内存地址空间的偏移量，即可获悉内存地址，整个过程只发生一次内存拷贝。

Binder中的一次拷贝指的是ipc数据只进行了一次拷贝，但是封装了数据的结构(binder_write_read)存在多次拷贝。

### Native层

ServiceManager功能：查询和注册服务。它是Binder IPC通信过程中的守护进程，本身也是一个Binder服务，但并没有采用libbinder中的多线程模型(与其它进程相比)来与Binder驱动通信，而是自行编写了binder.c直接和Binder驱动来通信，并且只有一个循环binder_loop来进行读取和处理事务，这样的好处是简单而高效。

ServiceManager启动后通过 binder_loop 开启循环，循环体中通过向Binder驱动发送BINDER_WRITE_READ命令，并往read_buffer中填充数据，Binder驱动执行binder_thread_read()读方法，然后由ServiceManager通过binder_parse方法解析数据(BR_)。

其它进程获取ServiceManager都是通过defaultServiceManager()方法来获取gDefaultServiceManager对象，如果不存在则创建该对象，创建过程包括调用open()打开binder驱动设备，利用mmap()映射内核的地址空间等。该方法等价于`new BpServiceManager(new BpBinder(0))`，0指向ServiceManager。

获取到 ServiceManager 实例后，服务注册的流程：

![服务注册](https://ljd1996.github.io/2020/06/30/Android-Binder%E5%8E%9F%E7%90%86%E4%BA%8C-ServiceManager/Binder%E5%8E%9F%E7%90%86.jpg)

oneway与非oneway：都需要等待Binder Driver的回应消息BR_TRANSACTION_COMPLETE。主要区别在于oneway的通信收到BR_TRANSACTION_COMPLETE则返回，而不会再等待BR_REPLY消息的到来。

- 如果oneway用于本地调用，则不会有任何影响，调用仍是同步调用。
- 如果oneway用于远程调用，则不会阻塞，它只是发送事务数据并立即返回。接口的实现最终接收此调用时，是以正常远程调用形式将其作为来自Binder线程池的常规调用进行接收。

### Framework层

获取ServiceManager实例代码: `ServiceManagerNative.asInterface(Binder.allowBlocking(BinderInternal.getContextObject()))` 等价于 `new ServiceManagerProxy(new BinderProxy(nativeData))`，其中 `nativeData->mObject = new BpBinder(0)`, BpBinder(0)作为Binder代理端，指向Native层的Service Manager。

Framework层的ServiceManager的实际工作交给了ServiceManagerProxy的成员变量BinderProxy，而BinderProxy通过JNI方式最终会调用BpBinder对象，因此可知上层Binder架构的核心功能依赖于Native架构的服务来完成。

**面试：Binder怎么验证pid？Binder权限认证？**

clearCallingIdentity/restoreCallingIdentity 方法涉及到两个属性：

- mCallingUid(记为UID)，保存Binder IPC通信的调用方进程的Uid
- mCallingPid(记为PID)，保存Binder IPC通信的调用方进程的Pid

```Cpp
status_t IPCThreadState::executeCommand(int32_t cmd)
{
    switch (cmd) {
        ...
        case BR_TRANSACTION:
        {
            binder_transaction_data tr;
            result = mIn.read(&tr, sizeof(tr));//将数据读取到tr中
            // ...
            const pid_t origPid = mCallingPid;
            const uid_t origUid = mCallingUid;
            
            mCallingPid = tr.sender_pid;
            mCallingUid = tr.sender_euid;
            // ...

            if (tr.target.ptr) {
                sp<BBinder> b((BBinder*)tr.cookie);
                const status_t error = b->transact(tr.code, buffer, &reply, tr.flags);
            }
            // ...

            mCallingPid = origPid;
            mCallingUid = origUid;
        }
    }
}
```

在Framework层，Binder采用JNI技术来调用Native层的Binder架构，从而为上层应用程序提供服务。在Native层中Binder是C/S架构，分为Bn端(Server)和Bp端(Client)，对于Java层在命名与架构上也比较类似，借用网上的一张图：

![Framework层](https://ljd1996.github.io/2020/06/30/Android-Binder%E5%8E%9F%E7%90%86%E4%B8%89-FrameWork/java_binder.jpg)

Framework层的ServiceManager类的实现最终是通过BinderProxy传递给Native层来完成的。

### 实例与总结

获取Binder的经典代码: `IWindowManager.Stub.asInterface(ServiceManager.getService("window"))`.

https://ljd1996.github.io/2020/07/09/Android-Binder%E5%8E%9F%E7%90%86%E5%9B%9B-%E5%AE%9E%E4%BE%8B%E4%B8%8E%E6%80%BB%E7%BB%93/#Binder%E6%9C%8D%E5%8A%A1%E8%B0%83%E7%94%A8%E5%8E%9F%E7%90%86

**AIDL, Service是怎么通信的？**

`Parcel.readStrongBinder()` 和 `Parcel.writeStrongBinder()` 方法。其中 writeStrongBinder(_result) 方法会将obj.hdr.type置为BINDER_TYPE_HANDLE。接着服务端进程会向Binder驱动发送BC_REPLY命令，Binder驱动执行binder_transaction方法，由于hdr->type等于BINDER_TYPE_HANDLE，因此驱动会执行binder_translate_handle方法。这里分两种情况：

- 当请求服务的进程与服务属于不同进程，则为请求服务所在进程创建binder_ref对象，指向服务进程中的binder_node；
- 当请求服务的进程与服务属于同一进程，则不再创建新对象，只是引用计数加1，并且修改type为BINDER_TYPE_BINDER或BINDER_TYPE_WEAK_BINDER。

这里是创建了一个binder_ref对象返回给客户端，客户端通过_result = _reply.readStrongBinder()返回一个BinderProxy对象。

**Android为什么要采用Binder作为IPC方式**

- 性能：Binder数据拷贝只需要一次，而管道、消息队列、Socket都需要2次，但共享内存方式一次内存拷贝都不需要；从性能角度看，Binder性能仅次于共享内存。
- 稳定性：Binder基于C/S架构，Client端有什么需求，直接发送给Server端去完成，架构清晰明朗，Server端与Client端相对独立，稳定性较好。
- 语言：Linux基于C语言(面向过程的语言)，而Android基于Java语言(面向对象的语句)，Binder符合面向对象的思想，将进程间通信转化为通过对某个Binder对象的引用调用该对象的方法，而其独特之处在于Binder对象是一个可以跨进程引用的对象，它的实体位于一个进程中，而它的引用却遍布于系统的各个进程之中。可以从一个进程传给其它进程，让大家都能访问同一Server，就像将一个对象或引用赋值给另一个引用一样。
- 安全：传统Linux IPC的接收方无法获得对方进程可靠的UID/PID，从而无法鉴别对方身份；Android系统中对外只暴露Client端，Client端将任务发送给Server端，Server端会根据权限控制策略，判断UID/PID是否满足访问权限。如果A进程和B进程进行IPC调用，当A的binder线程通过IPC调用到B的binder线程中时(B线程会保存A的IPC标记，实际就是IPCThread中的mCallingPid和mCallingUid)。

## 图形系统

https://juejin.cn/post/6898525503960186887

画面撕裂：单缓存

双缓存是让绘制和显示器拥有各自的buffer，GPU始终将完成的一帧图像数据写入到Back Buffer，而显示器使用Front Buffer，当屏幕刷新时，Front Buffer 并不会发生变化，当Back buffer准备就绪后，它们才进行交换。

**Jank**

在Android4.1之前，屏幕刷新也遵循上面的双缓存+VSync机制。如下图：

![](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/1de8fbcc6e874a1198d9d07ff8eb1814~tplv-k3u1fbpfcp-zoom-1.image)

Android 4.1之后：实现了Project Butter（黄油工程），drawing with VSync

![](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/1eebef125c2a4d9ebfa95fe104b3c9d1~tplv-k3u1fbpfcp-zoom-1.image)

三缓存：

![](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/e87a4b3d7581416ba29488ecf0a2701c~tplv-k3u1fbpfcp-zoom-1.image)

![图形系统](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/9d4108a9971b4b57928d7835236e300e~tplv-k3u1fbpfcp-zoom-1.image)

### Window机制

- AT.handleLaunchActivity()-->AT.performLaunchActivity()-->Activity.attach(), Activity.onCreate()-->Activity.setContentView()(解析xml)-->PhoneWindow.setContentView()-->创建DecorView, 并将布局加载到DecorView中名为com.android.internal.R.id.content的View里。
- AT.handleResumeActivity()-->AT.performResumeActivity(), Activity.makeVisible()-->WindowManager.addView()-->new ViewRootImpl().setView(view, wparams, panelParentView)-->requestLayout()绘制, WMS.addWindow()创建WindowState对象
- ViewRootImpl.checkThread(): 限制只能在主线程操作UI, 但是 ViewRootImpl 的实例化在 Activity.onResume 后面。
- Token验证: https://juejin.cn/post/6873669458742525960#heading-7

### View机制

- VRImpl.performTraversals()-->VRImpl.performMeasure(), VRImpl.performLayout(), VRImpl.performDraw
- VRImpl.performMeasure()-->View.measure()(该方法是final类型，只有父类–View有这个方法)-->View.onMeasure():
	- View 是自定义 View: View.measure -> (CustomView) View.onMeasure
	- View 是自定义 ViewGroup: View.measure -> (CustomViewGroup) View.onMeasure -> ViewGroup.measureChildWithMargins -> View.measure -> ...
- VRImpl.performLayout()-->View.layout()(View 和 ViewGroup 中都存在 layout 方法，ViewGroup 子类不能复写(final))-->View.onLayout()
	- View 是自定义 View: View.layout -> (CustomView) View.onLayout
	- View 是自定义 ViewGroup: View.layout -> (CustomViewGroup) ViewGroup.onLayout -> View.layout -> ...
- VRImpl.performDraw()-->无论使用软件绘制还是硬件绘制，都会调用到 View.draw(Canvas canvas) 方法:
	1. Draw the background
	2. If necessary, save the canvas' layers to prepare fading
	3. Draw view's content --> View.onDraw()
	4. Draw children --> ViewGroup.dispatchDraw() --> View.draw(Canvas canvas, ViewGroup parent, long drawingTime)
	5. If necessary, draw the fading edges and restore layers
	6. Draw decorations (scrollbars for instance)
	7. draw the default focus highlight

**MeasureSpec(为什么自定义View默认WRAP_CONTENT和MATCH_PARENT效果一样？)**

MeasureSpec是父控件提供给子View的一个参数（传递给DecorView的MeasureSpec是根据Window的LayoutParams来确定的），作为设定自身大小参考，这只是个参考，子View具体要多大，还是它自己说了算。

`ViewGroup.getChildMeasureSpec()` 会根据子View的布局参数和父容器的MeasureSpec值计算得到子View的MeasureSpec值：

![](https://ljd1996.github.io/2020/09/09/Android-View%E7%BB%98%E5%88%B6%E5%8E%9F%E7%90%86/getChildMeasureSpec.png)

从上面可以看出，子View设置为wrap_content时，其大小不超过parentSize, 父View在测量子View时，会将这个计算得到的MeasureSpec传给子View的onMeasure方法：

```java
protected void onMeasure(int widthMeasureSpec, int heightMeasureSpec) {
    setMeasuredDimension(getDefaultSize(getSuggestedMinimumWidth(), widthMeasureSpec),
            getDefaultSize(getSuggestedMinimumHeight(), heightMeasureSpec));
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

在`onMeasure()`中的getDefaultSize()的默认实现中，当View的测量模式是AT_MOST或EXACTLY时，View的大小都会被设置成子View MeasureSpec的specSize，即parentSize。

**LayoutInflater**

- root不为null，attachToRoot为true: 第三个参数设置为了true，表示将第一个参数所指定的布局添加到第二个参数的View中（不需要使用addView方法，否则会报错）。
- root不为null，attachToRoot为false: root布局作用是帮助resource布局生成布局参数，否则其根节点的布局将会失效，但是不将resource添加到root布局中，如果还想添加，需要使用addView方法。
- root为null: 当root为null时，不论attachToRoot为true还是为false，显示效果都是一样的。当root为null表示我不需要将第一个参数所指定的布局添加到任何容器中，同时也表示没有任何容器来来协助第一个参数所指定布局的根节点生成布局参数。

**View.post()**

```Java
public boolean post(Runnable action) {
    final AttachInfo attachInfo = mAttachInfo;
    if (attachInfo != null) {
        return attachInfo.mHandler.post(action);
    }
    getRunQueue().post(action);
    return true;
}
```

当 attachInfo 为 null 时(比如说 onCreate 中)，会调用 getRunQueue().post(action) 方法，其实就是将该 action 存入队列中。在 performTraversals 方法中有如下代码：

```Java
private void performTraversals() {
    // ...
    getRunQueue().executeActions(mAttachInfo.mHandler);
    // ...
    performMeasure();
    // ...
    performLayout();
    // ...
    performDraw();
}
```

getRunQueue().executeActions(mAttachInfo.mHandler) 也是由 attachInfo.mHandler.post 实现的。Choreographer 用来处理 Vsync 信号，当接收到 Vsync 信号后，会通过主线程的 Handler 发送消息，然后执行 performTraversals 中的绘制流程，即 performTraversals 的执行也是以Runnable的形式发送消息至主线程消息队列然后执行，那么在performTraversals()中再将我们通过View.post()添加到主线程的Runnable，就需要等待performTraversals()的代码执行完毕以后才能执行，那么View.post的Runnable代码就只能在执行完View的测量布局绘制以后才能执行，因此通过这种方法我们就可以获取到View的宽和高了。

**ViewTreeObserver**

ViewTreeObserver用来注册监听器，在ViewTree发生变化时收到回调，不能被外部实例化，需要通过android.view.View#getViewTreeObserver()方法来获取。

**事件分发机制**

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

**requestLayout与invalidate**

**invalidate**

调用 View.invalidate() 方法后会逐级往上调用父 View 的相关方法，最终在 Choreographer 的控制下调用 ViewRootImpl.performTraversals() 方法。只有满足 `mFirst || windowShouldResize || insetsChanged || viewVisibilityChanged || params != null ...` 等条件才会执行 measure 和 layout 流程，否则只执行 draw 流程，draw 流程的执行过程与是否开启硬件加速有关：

- 关闭硬件加速则从 DecorView 开始往下的所有子 View 都会被重新绘制。
- 开启硬件加速则只有调用 invalidate 方法的 View 才会重新绘制。

**requestLayout**

调用 View.requestLayout 方法后会依次调用 performMeasure, performLayout 和 performDraw 方法，调用者 View 及其父 View 会重新从上往下进行 measure, layout 流程，一般情况下不会执行 draw 流程(子 View 会通过判断其尺寸/顶点是否发生改变而决定是否重新 measure/layout/draw 流程)。

因此，当只需要进行重绘时可以使用 invalidate 方法，如果需要重新测量和布局则可以使用 requestLayout 方法，而 requestLayout 方法不一定会重绘，因此如果要进行重绘可以再手动调用 invalidate 方法。

### SurfaceFlinger

https://juejin.cn/post/6891980868798939150#heading-20

![SurfaceFlinger](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/5aba0725e87d42f08d8af7a91eed6870~tplv-k3u1fbpfcp-zoom-1.image)

Android 的优化策略：在 Vsync 信号到来后如果同时进行 App 的绘制和 SF 的合成流程，则可能会竞争 CPU 资源，从而影响效率。

**总结**

在 SurfaceFlinger 的启动流程中：

1. 首先会创建 SurfaceFlinger 对象，在构造器中创建了 DispSync 同步模型对象；
2. 然后执行初始化 SurfaceFlinger 的逻辑：
   - 注册监听，接收 HWC 的相关事件。
   - 启动 APP 和 SF 的 EventThread 线程，用来管理基于 DispSync 创建的两个 DispSyncSource 延时源对象，分别是用于绘制(app--mEventThreadSource)和合成(SurfaceFlinger--mSfEventThreadSource)。启动了 EventThread 线程后，会一直阻塞在 waitForEventLocked 方法中(期间会根据需要设置监听器)，直到**接收到 Vsync 信号**且**至少有一个连接正在等待 Vsync 信号**才会继续执行线程逻辑，即通知监听者；
   - 通过 MessageQueue.setEventThread 方法创建了一个连接，并通过 Looper.addFd 方法监听 BitTube 数据。
   - 创建 HWComposer 对象(通过 HAL 层的 HWComposer 硬件模块 或 软件模拟产生 Vsync 信号)，**现在的 Android 系统基本上都可以看成是通过硬件 HWComposer 产生 Vsync 信号，而不使用软件模拟，所以下面解析都只谈及硬件 HWComposer 的 Vsync 信号**；
   - 初始化非虚拟的显示屏；
   - 启动开机动画服务；
3. 最后执行 SurfaceFlinger.run 逻辑，该方法会在 SurfaceFlinger 主线程通过死循环执行 MessageQueue.waitMessage 方法等待消息的到来，其内部调用了 Looper.pollOnce 方法，该方法会从 Looper.addFd 方法监听的 BitTube 中读取数据，当有数据到来时执行对应的回调方法。

当硬件或软件模拟发出 Vsync 信号时：

1. 回调 SF 相关方法，SF 调用 DispSync 同步模型的方法处理 Vsync 信号(统计和计算模型的偏移和周期)，并根据返回值判断是否使能/关闭 HWC Vsync 信号的发出。
2. DispSync 根据计算的偏移和周期计算下次 Vsync 信号发生时间，并通知监听者 Vsync 信号到达的事件，传递给 DispSyncSource 延时源，延时源通过 EventThread 来管理 Vsync 信号的收发。
3. EventThread 调用连接 Connection 对象向 BitTube 发送数据，触发 addFd 函数中设置的回调方法，回调方法进而调用 SF.onMessageReceived 函数，然后进行图像的合成等工作。

另一方面，Choreographer 会通过上面创建的 APP 延时源 mEventThreadSource 对象及其对应的 EventThread 线程来监听同步模拟发出的 Vsync 信号，然后进行绘制(measure/layout/draw)操作。具体逻辑见 [Android-Choreographer原理](https://ljd1996.github.io/2020/09/07/Android-Choreographer原理/)。

### Choreographer

https://juejin.cn/post/6894206842277199880#heading-12

**总结**

- Choreographer: 使 CPU/GPU 的绘制是在 VSYNC 到来时开始。Choreographer 初始化时会创建一个表示对 Vsync 信号感兴趣的连接，当有绘制请求时通过 postCallback 方法请求下一次 Vsync 信号，当信号到来后才开始执行绘制任务。
- 只有当 App 注册监听下一个 Vsync 信号后才能接收到 Vsync 到来的回调。如果界面一直保持不变，那么 App 不会去接收每隔 16.6ms 一次的 Vsync 事件，但底层依旧会以这个频率来切换每一帧的画面(也是通过监听 Vsync 信号实现)。即当界面不变时屏幕也会固定每 16.6ms 刷新，但 CPU/GPU 不走绘制流程。
- 当 View 请求刷新时，这个任务并不会马上开始，而是需要等到下一个 Vsync 信号到来时才开始；measure/layout/draw 流程运行完后，界面也不会立刻刷新，而会等到下一个 VSync 信号到来时才进行缓存交换和显示。
- 造成丢帧主要有两个原因：一是遍历绘制 View 树以及计算屏幕数据超过了16.6ms；二是主线程一直在处理其他耗时消息，导致绘制任务迟迟不能开始(同步屏障不能完全解决这个问题)。
- 可通过Choreographer.getInstance().postFrameCallback()来监听帧率情况，其用法和原理参考 [postFrameCallback用法](https://ljd1996.github.io/2020/09/07/Android-Choreographer原理/)。

![Choreographer](https://ljd1996.github.io/2020/09/07/Android-Choreographer%E5%8E%9F%E7%90%86/Choreographer%E5%B7%A5%E4%BD%9C%E6%B5%81%E7%A8%8B.jpg)

可以使用 Choreographer.getInstance().postFrameCallback 来监听丢帧情况: https://ljd1996.github.io/2020/09/07/Android-Choreographer%E5%8E%9F%E7%90%86/#Choreographer-postFrameCallback

### Surface和软硬件绘制

https://juejin.cn/post/6896382932639580167#heading-20

![](https://p3-juejin.byteimg.com/tos-cn-i-k3u1fbpfcp/0bf7cddcb420444ca962143fa72f5019~tplv-k3u1fbpfcp-zoom-1.image)

软硬件绘制的 Canvas 不一样。

在 View 的 draw 过程中会接触到 Surface 的逻辑，通过它可以向 SurfaceFlinger 申请一块缓存区用来绘制。绘制任务可以分为软件绘制与硬件绘制两种。

- Java 层的 Surface 对象中 mNativeObject 属性指向 native 层中创建的 Surface 对象。
- Surface 对应 SurfaceFlinger 中的 Layer 对象，它持有 Layer 中的 BufferQueueProducer 指针(生产者)，通过这个生产者对象可以在绘制时向 BufferQueue 申请一块空闲的图形缓存区 GraphicBuffer，在 Surface 上绘制的内容会存入该缓存区内。
- SurfaceFlinger 通过 BufferQueueConsumer 消费者从 BufferQueue 中取出 GraphicBuffer 中的数据进行合成渲染并送到显示器显示。

Resterization: 栅格化(光栅化)。栅格化把 Button, TextView 等组件拆分到不同的像素上进行显示，这是一个很费时的操作，GPU可以加快栅格化的操作。

Android 系统的 UI 从绘制到显示在屏幕上可分为两个步骤：

1. Android APP 进程: 将 UI 绘制到一个图形缓冲区 GraphicBuffer 中，然后通知 SurfaceFlinger 进行合成。
2. SurfaceFlinger 进程: 将 GraphicBuffer 数据合成并交给屏幕缓存区去显示，这一步本身就是通过硬件(OpenGL 和 HardWare Composer)去完成的。

因此我们说的硬件加速一般是指在 APP 进程将图形通过 GPU 加速渲染到 GraphicBuffer 的过程。

**软件渲染**

- 当 App 更新部分 UI 时，CPU 会遍历 View Tree 计算出需要重绘的脏区，接着在 View 层次结构中绘制所有跟脏区相交的区域，因此软件绘制会绘制到不需要重绘的视图。
- 软件绘制的绘制过程是在主线程进行的，可能会造成卡顿等情况。
- 软件绘制把要绘制的内容写进一个 Bitmap 位图，在之后的渲染过程中，这个 Bitmap 的像素内容会填充到 Surface 的缓存区里。
- 软件绘制使用 Skia 库。

可以插入 checkThread?

**硬件渲染**

- 当 App 更新部分 UI 时，CPU 会计算出脏区，但是不会立即执行绘制命令，而是将 drawXXX 函数作为绘制指令(DrawOp)记录在一个列表(DisplayList)中，然后交给单独的 Render 线程使用 GPU 进行硬件加速渲染。
- 只需要针对需要更新的 View 对象的脏区进行记录或更新，无需更新的 View 对象则能重用先前 DisplayList 中记录的指令。
- 硬件加速是在单独的 Render 线程中完成绘制的，分担了主线程的压力，提高了响应速度。
- 硬件绘制使用 OpenGL 在 GPU 上完成，OpenGL 是跨平台的图形 API，为 2D/3D 图形处理硬件制定了标准的软件接口。听说在 Android 新版本中，Google 开始逐渐让 Skia 接手 OpenGL，实现间接统一调用。
- 硬件加速有几个缺陷：兼容性（部分绘制函数不支持速），内存消耗，电量消耗（GPU耗电）等。
- 从 Android 3.0(API 11)开始支持硬件加速，Android 4.0(API 14)默认开启硬件加速。

**软件绘制**

软件绘制可能会绘制到不需要重绘的视图，且其绘制过程在主线程进行的，可能会造成卡顿等情况。它把要绘制的内容写进一个 Bitmap 位图，其实就是填充到了 Surface 申请的图形缓存区里。

软件绘制可分为三个步骤：

1. Surface.lockCanvas -- dequeueBuffer 从 BufferQueue 中出队列一块缓存区。
2. View.draw -- 绘制内容。
3. Surface.unlockCanvasAndPost -- queueBuffer 将填充了数据的缓存区存入 BufferQueue 队列中，然后通知给 SurfaceFlinger 进行合成(请求 Vsync 信号)。

**硬件绘制**

硬件绘制会将绘制函数作为绘制指令(DrawOp)记录在一个列表(DisplayList)中，然后交给单独的 Render 线程使用 GPU 进行硬件加速渲染。它只需要针对需要更新的 View 对象的脏区进行记录或更新，无需更新的 View 对象则能重用先前 DisplayList 中记录的指令。

硬件绘制可分为两个阶段：

1. 构建阶段：将 View 的绘制操作(drawLine...)抽象成 DrawOp 操作并存入 DisplayList 中。
2. 绘制阶段：首先分配缓存区(同软件绘制)，然后将 Surface 绑定到 Render 线程，最后通过 GPU 渲染 DrawOp 数据。

硬件加速的内存申请跟软件绘制一样都是借助 Layer 中的 BufferQueueProducer 生产者从 BufferQueue 中出队列一块空闲缓存区 GraphicBuffer 用来渲染数据的，之后也都会通知 SurfaceFlinger 进行合成。不一样的地方在于硬件加速相比软件绘制而言算法可能更加合理，同时采用了一个单独的 Render 线程，减轻了主线程的负担。

**双缓冲**

一般来说将双缓冲用到的两块缓冲区称为 -- 前缓冲区(front buffer) 和 后缓冲区(back buffer)。显示器显示的数据来源于 front buffer 前缓存区，而每一帧的数据都绘制到 back buffer 后缓存区，在 Vsync 信号到来后会交互缓存区的数据(指针指向)，这时 front buffer 和 back buffer 的称呼及功能倒转。

**SurfaceView**

SurfaceView 是一种较之 TextView, Button 等更为特殊的 View, 它不与其宿主的 Window 共享一个 Surface, 而是有自己的独立 Surface。并且它可以在一个独立的线程中绘制 UI。因此 SurfaceView 一般用来实现比较复杂的图像或动画/视频的显示。

- SurfaceView 在绘图时实现了双缓冲机制(独立的 Surface)
- 普通 View 在绘图时会绘制到 Bitmap 中，然后通过其所在 Window 的 Surface 对象实现双缓冲。

SurfaceView 方法中 draw 和 dispatchDraw 的参数 canvas 是从宿主的 Surface 中获取的，因此在该 canvas 上绘制的内容都会出现在宿主的 Surface 上。所以可以看到 SurfaceView.draw 和 SurfaceView.dispatchDraw 方法的逻辑是：如果当前 SurfaceView 不是用作宿主窗口面板，则 SurfaceView 在其宿主窗口 Surface 上的操作只是清空 Canvas 区域，因为 SurfaceView 的内容是需要展现在自己单独的 Surface 上的(像上面的示例一样，通过其 Surface 拿到一个 Canvas 并在一个独立线程在其上进行绘制)。

## 框架源码

### OkHttp

https://ljd1996.github.io/2020/04/27/OkHttp%E6%BA%90%E7%A0%81%E8%A7%A3%E6%9E%90

![OkHttp](https://ljd1996.github.io/2020/04/27/OkHttp%E6%BA%90%E7%A0%81%E8%A7%A3%E6%9E%90/OkHttp%E6%B5%81%E7%A8%8B.jpg)

- 策略模式(缓存策略)
- 责任链模式(拦截器的链式调用)
- 享元模式(线程池和连接池)

**调度器**

```java
ThreadPoolExecutor(0, Int.MAX_VALUE, 60, TimeUnit.SECONDS, SynchronousQueue(), threadFactory("$okHttpName Dispatcher", false))
```

OkHttp 中的线程池会一直创建新的线程来执行任务，为了防止启动的线程数过多，OkHttp 自身通过 maxRequests 参数限制最大同时请求书，默认为 64。如果超过了这个限制，则不会再往 executableCalls 中添加异步Call，而会在每个 AsyncCall 执行完后都会调用 dispatcher.finished(this) 方法，该方法又会重新调用 promoteAndExecute() 添加待执行的任务，即将等待队列放入到执行队列中。

**BridgeInterceptor**

BridgeInterceptor 拦截器的功能如下：

- 应用层和网络层的桥接拦截器；
- 添加固定的header，比如Host、Content-Length、Content-Type、User-Agent等等。
- 设置gzip压缩，并在接收到内容后进行解压。省去了应用层处理数据解压的麻烦；
- 添加cookie，保存响应结果的cookie；

**CacheInterceptor**

OkHttp 通过 CacheInterceptor 来处理缓存相关的逻辑，OKHttp 默认只支持 get 请求的缓存，像 post 这种请求，缓存的意义不大。在使用时可以通过两方面来设置缓存：

- 在OkHttpClient中设置缓存的路径和缓存(DiskLruCache)的大小: `new OkHttpClient.Builder().cache(Cache cache)`。
- 在Request中设置缓存条件(Cache-Control): `new Request.Builder().cacheControl(CacheControl cacheControl)`。

OkHttp 默认没有上述设置，如需要使用缓存，需要我们自己添加配置。OkHttp 中通过 CacheStrategy 来设置缓存策略，CacheInterceptor 中缓存策略的生成与 Request 和缓存的 Response 有关。在CacheStrategy中影响到缓存策略的因素有：

- Request 中 HTTP 和 Cache 条件。
- 缓存 Response 中 code 和 headers 中的头部字段。

最终会得到 CacheStrategy 的两个成员变量 networkRequest 和 cacheResponse。接下来看看缓存拦截器的源码：

```Kotlin
class CacheInterceptor(internal val cache: Cache?) : Interceptor {
  override fun intercept(chain: Interceptor.Chain): Response {
    val call = chain.call()
    // 获取 request 对应缓存的 Response, 如果用户没有设置 Cache 则 cacheCandidate 为 null
    val cacheCandidate = cache?.get(chain.request())
    // 获取缓存策略
    val strategy = CacheStrategy.Factory(System.currentTimeMillis(), chain.request(), cacheCandidate).compute()
    // networkRequest 为 null 时说明不使用网络请求
    val networkRequest = strategy.networkRequest
    val cacheResponse = strategy.cacheResponse
    // 缓存无效则关闭资源
    if (cacheCandidate != null && cacheResponse == null) {
      // The cache candidate wasn't applicable. Close it.
      cacheCandidate.body?.closeQuietly()
    }

    // 禁止使用网络且 cacheResponse 为空则返回 504
    if (networkRequest == null && cacheResponse == null) {
      return Response.Builder()... // 504
    }

    // 禁止网络且存在有效的 cacheResponse 则直接返回缓存的响应
    if (networkRequest == null) {
      return cacheResponse!!.newBuilder().cacheResponse(stripBody(cacheResponse))...
    }

    // 调用剩下的拦截器逻辑进行网络请求
    var networkResponse: Response? = chain.proceed(networkRequest)

    // 如果之前存在缓存 cacheResponse 则更新它
    if (cacheResponse != null) {
      // 更新
    }

    // 构建响应
    val response = networkResponse!!.newBuilder()
        .cacheResponse(stripBody(cacheResponse))
        .networkResponse(stripBody(networkResponse))
        .build()

    if (cache != null) {
      if (response.promisesBody() && CacheStrategy.isCacheable(response, networkRequest)) {
        // 设置过缓存且策略支持缓存，则将响应缓存起来
      }
    }

    return response
  }
}
```

总结一下缓存拦截器的逻辑：

- 如果用户没有设置 Cache 则不会使用缓存，且返回的网络 Response 也不会被缓存起来。
- 如果用户设置了 Cache, 则在进行网络请求前会根据当前时间, Request 中的字段以及之前缓存的 Response 生成一个缓存策略，策略中包括 networkRequest(为空表示不使用网络) 和 cacheResponse(缓存的响应)。
- 如果缓存无效则关闭资源，接着往下走。
- 如果禁止使用网络且 cacheResponse 为空则返回 504。
- 如果禁止网络且存在有效的 cacheResponse 则直接返回缓存的响应。
- 否则调用剩下的拦截器逻辑进行网络请求，拿到网络响应 networkResponse。
- 如果之前存在缓存 cacheResponse 则根据 networkResponse 更新缓存。
- 如果设置过缓存且策略支持缓存，则将响应缓存起来。

**ConnectInterceptor**

ConnectInterceptor 负责 DNS 解析和 Socket 连接(包括 TLS 连接)。

最终建立 Socket 连接是通过 ExchangeFinder.findConnection() 方法来完成的。这个方法的逻辑如下：

1. 检查当前 ExchangeFinder 中 RealCall 所保存的 Connection 是否可重用，如可用则重用它；
2. 检查当前连接池 ConnectionPool 中是否有满足此次请求的 Connection(通过 connectionPool.callAcquirePooledConnection(routes参数传空) 方法), 有则重用；
3. 检查当前 RouteSelector 列表中，是否还有可用Route(Route 是 proxy, IP 地址的包装类)，如果有可用路由则通过路由创建新的连接 RealConnection 对象，如果没有可用路由就发起 DNS 请求创建路由并在连接池中查找可用连接(通过 connectionPool.callAcquirePooledConnection(传入routes参数) 方法)，如没找到可用连接则创建新的 RealConnection 对象；
4. 在创建新的连接后，再通过 connectionPool.callAcquirePooledConnection() 方法查找连接池中是否出现了新的可用连接，有则合并，即关闭新创建的连接，复用连接池中的连接；
5. 没有出现可合并的连接则用新的 RealConnection 连接服务器，连接成功后保存到 ConnectionPool 中。

关于连接池的相关问题：

- 连接池是为了解决频繁的进行建立Sokcet连接（TCP三次握手）和断开Socket（TCP四次分手）设计的。
- 连接池实现的类是 RealConnectionPool，它负责存储与清除的工作，存储通过双端队列存储，删除交给了线程池处理。
- 在每次创建 RealConnection 或从连接池中拿一次 RealConnection 都会给 RealConnection 的 calls 集合添加一个弱引用的 call 对象，添加它主要是为了后面判断该连接是否在使用中。
- 在把连接放入连接池中时，会执行删除任务，删除任务中会判断当前连接有没有在使用中，有没有正在使用通过 RealConnection 的 calls 集合的 size 是否为 0 来判断，如果不在使用中，找出空闲时间最长的连接，如果空闲时间最长的连接超过了 keep-alive 时长或者空闲的连接数超过了设置的连接数，则会把存活时间最长的连接从连接池中删除。

在执行完 ConnectInterceptor 之后，按照顺序执行的规定，所有的 NetworkInterceptor 会开始执行，此时 Socket 连接已经建立了，可以通过 realChain 拿到 Socket 做一些自定义操作，这也就是为什么称之为 NetworkInterceptor 的原因。

```Kotlin
// RealConnectionPool
private val connections = ConcurrentLinkedQueue<RealConnection>()

// RealConnection
val calls = mutableListOf<Reference<RealCall>>()
```

**CallServerInterceptor**

CallServerInterceptor 负责传输 Http 头和 Body 数据。

### Glide

https://ljd1996.github.io/2019/11/18/Glide%E6%BA%90%E7%A0%81%E8%A7%A3%E6%9E%90

**ListView/RecyclerView**

在 ListView 或 RecyclerView 中加载图片的代码和在单独的 View 中加载完全一样。Glide 已经自动处理了 View 的复用和请求的取消：

```Java
public void onBindViewHolder(ViewHolder holder, int position) {
  String url = urls.get(position);
  Glide.with(fragment).load(url).into(holder.imageView);
}
```

对 View 调用 clear() 或 into(view) 后在此之前的加载操作会被取消，并且在方法调用完成后，Glide 不会改变 view 的内容。如果忘记调用 clear()，而又没有开启新的加载操作，那么就会出现这种情况：已经为一个 view 设置好了一个 Drawable，但该 view 在之前的位置上使用 Glide 进行过加载图片的操作，Glide 加载完毕后可能会将这个 view 改回成原来的内容。

**with(context)**

注意上面的 getAnnotationGeneratedGlideModules 方法，它用来处理开发者通过 @GlideModule 注解自定义的 AppGlideModule 类。在编译期间如果存在通过 @GlideModule 注解修饰的类，那么 Glide 会通过注解处理器生成一个继承自 GeneratedAppGlideModule 的类，里面有自定义的一些配置或者 ModelLoader 等，这样通过 Glide.get() 获取到的 Glide 实例便会自动应用这些配置。

**缓存**

![缓存](https://ljd1996.github.io/2019/11/18/Glide%E6%BA%90%E7%A0%81%E8%A7%A3%E6%9E%90/cache_process.webp)

**总结**

![总结](https://ljd1996.github.io/2019/11/18/Glide%E6%BA%90%E7%A0%81%E8%A7%A3%E6%9E%90/%E5%8A%A0%E8%BD%BD%E6%B5%81%E7%A8%8B.webp)


开发一个图片加载框架必要的需求：

- 异步加载：最少两个线程池(读磁盘/网络请求)
- 切换到主线程：Handler
- 缓存：LruCache、DiskLruCache
- 防止OOM：软引用，弱引用，LruCache，Bitmap像素存储位置等
- 内存泄露：生命周期管理
- 列表滑动加载的问题：RecycleView加载图片错乱可以设置Tag(url)

### Arouter

https://ljd1996.github.io/2021/02/07/Android-Arouter%E6%BA%90%E7%A0%81%E8%A7%A3%E6%9E%90/

ARouter 的核心流程可以分成三个步骤：

- 编译期注解处理：通过注解处理器配合 JavaPoet 实现了在编译期间生成 IRouteRoot, IProviderGroup, IProvider, IInterceptor 等的子类，在这些类中会装载注解相关的信息；
- 初始化：通过 ARouter.init 方法，查找 com.alibaba.android.arouter.routes 包下的所有类，这些都是第一步中注解处理器生成的类。然后将这些类信息存入 Warehouse 中的对应容器里。
- 路由查找：通过 navigation 方法，从 Warehouse 中查找对应信息并执行相应逻辑。

```Java
public class Test {
    @Autowired
    HelloService helloService;

    @Autowired(name = "/yourservicegroupname/hello")
    HelloService helloService2;

    HelloService helloService3;

    HelloService helloService4;

    public Test() {
        // !!!!!!!!!!!!
        ARouter.getInstance().inject(this);
    }

    public void testService() {
        // 1. (推荐)使用依赖注入的方式发现服务,通过注解标注字段,即可使用，无需主动获取
        // Autowired注解中标注name之后，将会使用byName的方式注入对应的字段，不设置name属性，
        // 会默认使用byType的方式发现服务(当同一接口有多个实现的时候，必须使用byName的方式发现服务)
        helloService.sayHello("Vergil");
        helloService2.sayHello("Vergil");

        // 2. 使用依赖查找的方式发现服务，主动去发现服务并使用，下面两种方式分别是byName和byType
        helloService3 = ARouter.getInstance().navigation(HelloService.class);
        helloService4 = (HelloService) ARouter.getInstance().build("/yourservicegroupname/hello").navigation();
    }
}

public class LoginActivity$$ARouter$$Autowired implements ISyringe {
  private SerializationService serializationService;

  @Override
  public void inject(Object target) {
    serializationService = ARouter.getInstance().navigation(SerializationService.class);
    LoginActivity substitute = (LoginActivity)target;
    substitute.userName = substitute.getIntent().getExtras() == null ? substitute.userName : substitute.getIntent().getExtras().getString("userName", substitute.userName);
    substitute.userPassword = substitute.getIntent().getExtras() == null ? substitute.userPassword : substitute.getIntent().getExtras().getString("userPassword", substitute.userPassword);
    substitute.person = substitute.getIntent().getExtras() == null ? substitute.person : substitute.getIntent().getExtras().getString("person", substitute.person);
  }
}
```

### RePlugin

- 单例模式
- 代理模式：类加载器
- 外观/门面模式

## 项目

### 后台启动

- https://juejin.cn/post/6907817072185737224
- https://juejin.cn/post/6923426897712349198
- https://juejin.cn/post/6920047146590797837

隐藏 API 的调用有「豁免」条件，即只要它是豁免的，则即使它在黑名单中，也会被放行。这种方式暴露给了 Java 层，因此可以通过 VMRuntime.setHiddenApiExemptions 方法来实现。

### 插件化

- https://ljd1996.github.io/2020/02/11/Android%E6%8F%92%E4%BB%B6%E5%8C%96%E5%8F%8A%E7%83%AD%E4%BF%AE%E5%A4%8D/
- https://ljd1996.github.io/2020/03/19/RePlugin%E5%8E%9F%E7%90%86%E8%A7%A3%E6%9E%90/

**类加载器**

- ClassLoader: 抽象类，其中定义了 ClassLoader 的主要功能，子类重写 findClass 方法即可。
- BootClassLoader: 在 ClassLoader.java 中，使用默认修饰符，因此我们无法直接访问到它。它加载的是系统类，如 HashMap, Intent, Activity 等。
- BaseDexClassLoader: 是 PathClassLoader 和 DexClassLoader 的父类，其内有一个 DexPathList 属性，实现了 findClass 方法逻辑，PathClassLoader 和 DexClassLoader 都只是在构造函数上对其做了简单封装而已。
- PathClassLoader: 它是 App 加载自身 Dex 文件所用到的类加载器，如 MainActivity, AppCompatActivity 等，其 parent 是 BootClassLoader。
- DexClassLoader: 可以加载 dex 或 apk 等文件，可用于执行动态加载，因此很多插件化方案都是采用 DexClassLoader。

**热修复/插件化原理**

类加载过程：以 PathClassLoader 加载为例，它会调用父类的 ClassLoader.loadClass() 方法，这个方法在上面已经看了，它遵循双亲委派原则，当 parent 加载不到时则调用自身的 findClass 方法，其父类加载器也是这个逻辑。因此会调用到 BaseDexClassLoader.findClass() 方法，这个方法会借助 DexPathList.findClass() 方法来加载。最终会调用 native 方法来查找 .dex 文件中相应的类，并在 native 层创建目标类的对象并添加到虚拟机列表。

在 DexPathList.findClass() 过程，一个Classloader可以包含多个dex文件，每个dex文件被封装到一个Element对象，这些Element对象排列成有序的数组dexElements。当查找某个类时，会遍历所有的dex文件，如果找到则直接返回，不再继续遍历dexElements。也就是说当两个类不同的dex中出现，会优先处理排在前面的dex文件，这便是热修复的核心精髓，将需要修复的类所打包的dex文件插入到dexElements前面。

**RePlugin**

业务原因，只做了一个版本，因此没有再深入考虑后续的兼容性问题。

项目结构: https://ljd1996.github.io/2020/03/19/RePlugin%E5%8E%9F%E7%90%86%E8%A7%A3%E6%9E%90/#%E9%A1%B9%E7%9B%AE%E7%BB%93%E6%9E%84

类加载器：

- RePluginClassLoader中主要是重载了loadClass方法，它首先会尝试从PluginDexClassLoader中加载，加载失败才会使用原ClassLoader加载。
- PluginDexClassLoader从宿主ClassLoader中反射获取loadClass方法，当自己的loadClass方法找不到类时，从宿主Loader中加载。

相关概念：

- 唯一Hook
- Persistent进程：Persistent进程是一个服务器进程，插件的安装，卸载，更新，状态判断等全部都在这个Server端完成。
- 坑位

Replugin框架将插件的管理工作统一放在一个进程中，而其他进程需要通过插件管理进程返回的Binder对象来进行操作，这样既保证了信息的安全性，又可以分担其他进程的工作压力。

插件安装：类似 PKMS 逻辑。Replugin中的插件分为内置插件和外置插件：

- 内置的插件的安装时在初始化的时候就自动安装和加载了，在插件管理进程初始化的时候会扫描assest目录下的一个叫plugins-builtin.json的文件，并将插件信息封装成Plugin对象并存储在内存里。
- 外置插件的安装需要调用Replugin.install()方法来安装插件，这个过程和内置插件类似，区别就是内置插件是通过assest目录下的json文件来生成插件对象，外置插件则是通过获取插件apk的PackageInfo来生成插件对象，但是并不会处理apk中的dex、so库、资源等，只有当真正使用这个插件中的类时才会去真正的解析加载这个插件。

插件/宿主间Binder: 通过 ContentProvider&Binder 实现。

**进程管理**

![](https://ljd1996.github.io/2020/03/19/RePlugin%E5%8E%9F%E7%90%86%E8%A7%A3%E6%9E%90/%E8%87%AA%E5%AE%9A%E4%B9%89%E8%BF%9B%E7%A8%8BActivity.webp)

资源：在 RePlugin 中都是通过指定插件名去获取对应插件里的资源的，并没有直接查询所有插件的 Resource 中的资源，插件资源之间比较独立，因此不存在插件之间资源 id 冲突的问题，也就不需要修改 aapt 的方式解决资源冲突。

```Java
PackageInfo packageInfo = getPackageManager().getPackageArchiveInfo(APK_PATH, PackageManager.GET_ACTIVITIES);
// ...
Resources resources = getPackageManager().getResourcesForApplication(packageInfo.applicationInfo);
// ...
```

思考：关于这种 Hook 系统 ClassLoader 的方式，是否可以修改成给宿主 PathClassLoader 加一个 parent ClassLoader 呢？这样根据 “双亲委派” 的逻辑，加上去的这个 parent ClassLoader 理论上也是能完成 RePlugin 想要做的事。

**Shadow**

Shadow 最大的两个亮点是：

- 零反射
- 框架自身动态化

思想：任何软件工程遇到的问题都可以通过增加一个中间层来解决。

插件Activity生命周期：在宿主中注册并启动一个壳子Activity，这个壳子Activity什么都不自己做，想办法让插件Activity的各个生命周期方法实现代码成为壳子Activity的各个生命周期实现方法的代码。因此我们根本不需要插件Activity是一个系统Activity的子类，于是通过AOP方式，将插件中 Activity 改成继承自一个普通类，这个普通类上定义一些跟系统Activity类一样的生命周期方法，且设置成public，这样壳子Activity以这个普通类类型持有插件Activity就可以直接调用插件Activity的生命周期方法了。这样实现既不用反射也不用私有API。

跨进程：借助一个 Servide--PluginProcessService 实现。

其实整个框架看下来，没有什么黑科技，就是代理 Activity 的原理加上设计模式的运用。

简化代码：

```Java
// 启动插件 Activity
Bundle bundle = new Bundle();
bundle.putString("key", "com.hearing.demo.PluginActivity");
Intent intent = new Intent(context, MiddleActivity.class);
intent.putExtras(bundle);
context.startActivity(intent);        

// 中间 Activity
public class MiddleActivity extends AppCompatActivity implements PluginDelegator {

    private PluginActivity pluginActivity;

    @Override
    public void onCreate(@Nullable Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        String cls = getIntent().getStringExtra("key");
        try {
            // 创建插件 Activity 实例
            pluginActivity = (PluginActivity) Class.forName(cls).newInstance();
            pluginActivity.setDelegator(this);
            pluginActivity.onCreate(savedInstanceState);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override
    public void onDestroy() {
        super.onDestroy();
        pluginActivity.onDestroy();
    }
}

// 插件 Activity
public class PluginActivity implements IPluginActivity {

    private PluginDelegator mDelegator;

    public void setDelegator(PluginDelegator delegator) {
        mDelegator = delegator;
    }

    @Override
    public void onCreate(Bundle savedInstanceState) {
        mDelegator.setContentView(R.layout.activity_plugin);
    }

    @Override
    public void onDestroy() {
        Toast.makeText(MainApplication.sApplication, "Plugin onDestroy", Toast.LENGTH_SHORT).show();
    }
}
```

### WebSocket

WebSocket协议是一个网络协议，允许两个相连的端在一个TCP连接上进行全双工消息通信，连接会一直保活，直到其中一方决定终止连接，避免了每次通信开始前重新建立连接的昂贵代价。

websocket协议是基于tcp的网络协议，实现了浏览器与客户端的全双工通信,与http协议不同的是，它允许服务器主动推送消息给客户端。

它开始活动并被称为打开阶段握手。如果服务器愿意接受连接，则将打开阶段握手响应发送给客户端，此时TCP连接已经建立，能够保证WebSocket消息的往返传递。连接一直保持直到任意一方终止连接，或者某些外部因素导致连接关闭。

WebSocket协议主要使用2种帧：控制帧和数据帧。其中控制帧用于执行一些协议内部功能逻辑，又分为3种：Close、Ping和Pong，Close即请求关闭连接，Ping-Pong看起来天生一对，常被用于心跳检测；数据帧携带了应用程序数据。
