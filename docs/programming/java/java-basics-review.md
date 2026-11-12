---
title: Java基础部分复习
tags: Java基础
---

## 一、Java基础部分

### 1. String、StringBuilder、StringBuffer

 - String类是final不能被继承,对String对象的任何改变(replace、concat、substring)都不影响到原对象，相关的任何change操作都会生成新的对象

**问题一： String str="hello world"和String str=new String("hello world")的区别？**
**问题二：阿里面试官：String长度有限制吗？是多少？** https://zhuanlan.zhihu.com/p/344262944

*运行时理论可以达到4G，在编译期间只能达到65534个长度。*

>首先字符串的内容是由一个字符数组 char[] 来存储的，由于数组的长度及索引是整数，且String类中返回字符串长度的方法length() 的返回值也是int ，所以通过查看java源码中的类Integer我们可以看到Integer的最大范围是2^31 -1,由于数组是从0开始的，所以数组的最大长度可以使【0~2^31】通过计算是大概4GB。
>
>class文件格式的定义以及常量池中对String类型的结构体定义我们可以知道对于索引定义了u2，就是无符号占2个字节，2个字节可以表示的最大范围是2^16 -1 = 65535。

**问题三：**String、StringBuilder、StringBuffer效率？https://blog.csdn.net/u010002184/article/details/72469488

*一般来说 执行时间上从快到慢 StringBuilder、StringBuffer、String*

+= 在字节码生成阶段会生成StringBuilder对象

```
String string = "";
for(int i=0;i<10000;i++){
    string += "hello";  // 字节码内部会生成大量的StringBuilder对象
    // StringBuilder str = new StringBuilder(string);
    // str.append("hello");
    // str.toString();
}
```
```java
String str1 = "msb";
String str2 = str1 + "hello" + "world";
  private void test();
    descriptor: ()V
    flags: ACC_PRIVATE
    Code:
      stack=2, locals=3, args_size=1
         0: ldc           #2                  // String msb
         2: astore_1
         3: new           #3                  // class java/lang/StringBuilder
         6: dup
         7: invokespecial #4                  // Method java/lang/StringBuilder."<init>":()V
        10: aload_1
        11: invokevirtual #5                  // Method java/lang/StringBuilder.append:(Ljava/lang/String;)Ljava/lang/StringBuilder;
        14: ldc           #6                  // String helloworld
        16: invokevirtual #5                  // Method java/lang/StringBuilder.append:(Ljava/lang/String;)Ljava/lang/StringBuilder;
        19: invokevirtual #7                  // Method java/lang/StringBuilder.toString:()Ljava/lang/String;
        22: astore_2
        23: return
```

```java
String str1 = null;
str1 += "hello" + "world";
  private void test();
    descriptor: ()V
    flags: ACC_PRIVATE
    Code:
      stack=2, locals=2, args_size=1
         0: aconst_null
         1: astore_1
         2: new           #2                  // class java/lang/StringBuilder
         5: dup
         6: invokespecial #3                  // Method java/lang/StringBuilder."<init>":()V
         9: aload_1
        10: invokevirtual #4                  // Method java/lang/StringBuilder.append:(Ljava/lang/String;)Ljava/lang/StringBuilder;
        13: ldc           #5                  // String helloworld
        15: invokevirtual #4                  // Method java/lang/StringBuilder.append:(Ljava/lang/String;)Ljava/lang/StringBuilder;
        18: invokevirtual #6                  // Method java/lang/StringBuilder.toString:()Ljava/lang/String;
        21: astore_1
        22: return
```

- StringBuilder和StringBuffer类拥有的成员属性以及成员方法基本相同，区别是StringBuffer类的成员方法前面多了一个关键字：synchronized

### 2. 抽象类与接口
1）抽象类可以提供成员方法的实现细节，而接口中只能存在public abstract 方法；
2）抽象类中的成员变量可以是各种类型的，而接口中的成员变量只能是public static final类型的；
3）接口中不能含有静态代码块以及静态方法，而抽象类可以有静态代码块和静态方法；
4）一个类只能继承一个抽象类，而一个类却可以实现多个接口。

### 3. 内部类
(一) 把类定义在另一个类的内部，该类就被称为内部类。
(二) 内部类的访问规则
​ - A:可以直接访问外部类的成员，包括私有
​ - B:外部类要想访问内部类成员，必须创建对象
(三) 内部类的分类
​ - A：成员内部类
​ - B：局部内部类
​ - C：静态内部类
​ - D：匿名内部类

**成员内部类**： 就是位于外部类成员位置的类。特点：可以使用外部类中所有的成员变量和成员方法（包括private的）

```
//成员内部类不是静态的：
外部类名.内部类名 对象名 = new 外部类名.new 内部类名();
//成员内部类是静态的：
外部类名.内部类名 对象名 = new 外部类名.内部类名();  
```

**静态内部类** : static 所修饰的内部类，也可以称作静态内部类。
特点：不能使用外部类的非static成员变量和成员方法。静态内部类只能访问静态的外部属性和方法。

> 非静态内部类编译后会默认的保存一个指向外部类的引用，而静态类却没有。

```
class Outer {
    public int age = 18;    
    class Inner {
        public int age = 20;    
        public viod showAge() {
            int age  = 25;
            System.out.println(age);//空1
            System.out.println(this.age);//空2
            System.out.println(Outer.this.age);//空3
        }
    }
  } 
```

**局部内部类** : 定义在一个方法或者一个作用域里面的类
特点：主要是作用域发生了变化，只能在自身所在方法和属性中被使用

```
  //在局部位置，可以创建内部类对象，通过对象调用和内部类方法
  class Outer {
      private int age = 20;
      public void method() {
          final int age2 = 30;
          class Inner {
              public void show() {
                  System.out.println(age);
                  //从内部类中访问方法内变量age2，需要将变量声明为最终类型。
                  System.out.println(age2);
              }
          }
          
          Inner i = new Inner();
          i.show();
      }
  }
```

**为什么局部内部类访问局部变量必须加final修饰呢？（JDK1.7及其之前）**

 - 内部类中存在要用到的外部变量的引用, 存于内部类成员变量中, 在内部类构造时传入（字节码可以确认）
 - 为了保证内部的引用与外部的引用指向一致, 所以必须是final
 - jdk1.8及后续版本可以不显式声明final
>因为将数据拷贝完成后，如果不用final修饰，则原先的局部变量可以发生变化。这里到了问题的核心了，如果局部变量发生变化后，匿名内部类是不知道的（因为他只是拷贝了局不变量的值，并不是直接使用的局部变量）。
>这里举个栗子：原先局部变量指向的是对象A，在创建匿名内部类后，匿名内部类中的成员变量也指向A对象。但过了一段时间局部变量的值指向另外一个B对象，但此时匿名内部类中还是指向原先的A对象。那么程序再接着运行下去，可能就会导致程序运行的结果与预期不同。

```
【JDK8】
public void test(String str) {
    str = "aaa";
    new Thread(() -> {
        System.out.println(str);
        //报错：Variable used in lambda expression should be final or effectively final
    }).start();
}
```

**匿名内部类** : 一个没有名字的类，是内部类的简化写法, 因为没有名字，所以匿名内部类只能使用一次

**使用内部类的原因**

- (一) 封装性 
- (二) 实现多继承
- (三) 用匿名内部类实现回调功能
- (四) 解决继承及实现接口出现同名方法的问题

参考：https://juejin.cn/post/7037139668718059534

### 4. this、super底层原理

**this**
 - 在 Java 中，每当一个对象创建后，Java 虚拟机都会给这个对象分配一个指向自身的引用，也就是 this。同时如果对象是子类对象，则还会有一个 super 引用指向当前对象的父类对象。
 - 在类的方法定义中使用 this 关键字，表示使用该方法的对象的引用。
 - 在一个类中，this 可以表示该类的当前实例。
 - this 是对当前类对象的引用，对象只有被实例化才存在。

> this 的本质是：编译器在调用某个实例方法时，实际上会把当前的实例对象的引用作为第一个参数传递给方法。 
> super 的本质是：当我们 new 一个子类对象的时候，子类除了生成一个 this 引用指向自身，还会生成一个指向其直接父类对象的引用 super。如果子类在继承父类的非私有的法和成员变量时，没有同名的方法和变量，可以直接通过名称使用父类的方法和变量。如果子类存在与父类同名的方法和成员变量时，要想区别访问父类和自身的变量和方法，需要使用 super 关键字调用父类的方法和属性。
> super 关键字的底层原理就是靠 INVOKESPECIAL 指令

注意：this(...)和super(...)都只能放在构造器的第一行，所以二者不能共存在同一个构造器中

### 5. 多态实现原理

多态是面向对象编程语言的重要特性，它允许基类的指针或引用指向派生类的对象，而在具体访问时实现方法的动态绑定。

 - 编译时多态：方法重载都是编译时多态。根据实际参数的数据类型、个数和次序，Java在编译时能够确定执行重载方法中的哪一个。
 - 运行时多态：继承、接口。程序运行时，Java从实例所属的类（new 类）开始寻找匹配的方法执行，如果当前类中没有匹配的方法，则沿着继承关系逐层向上，依次在父类或各祖先类中寻找匹配方法，直到Object类。

#### 5.1 Java 的方法调用方式

Java 的方法调用有两类，**动态方法调用**与**静态方法调用**。
 - 静态方法调用是指对于类的静态方法的调用方式，是静态绑定的；
 - 而动态方法调用需要有方法调用所作用的对象，是动态绑定的。

类调用 (invokestatic) 是在编译时刻就已经确定好具体调用方法的情况，而实例调用 (invokevirtual) 则是在调用的时候才确定具体的调用方法，这就是动态绑定，也是多态要解决的核心问题。

**以 invokevirtual 指令为例，在执行时，大致可以分为以下几步：**

1. 先从操作栈中找到**对象的实际类型 class**；
2. 找到 class 中与被调用方法签名相同的方法，如果有访问权限就返回这个方法的直接引用，如果没有访问权限就报错 java.lang.IllegalAccessError ；
3. 如果第 2 步找不到相符的方法，就去**搜索 class 的父类**，按照继承关系自下而上依次执行第 2 步的操作；
4. 如果第 3 步找不到相符的方法，就报错 java.lang.AbstractMethodError ；

可以看到，如果子类覆盖了父类的方法，则在多态调用中，动态绑定过程会首先确定实际类型是子类，从而先搜索到子类中的方法。这个过程便是方法覆盖的本质。

>JVM的方法调用指令有四个，分别是invokestatic，invokespecial，invokesvirtual和invokeinterface。前两个是静态绑定，后两个是动态绑定的。

参考[Java多态实现原理](https://www.cnblogs.com/kaleidoscope/p/9790766.html)

### 6. 枚举Enum原理

```
public enum ApplicationInterfaceTypeEnum {
    dubbo("dubbo", 1), webapp("webapp", 2), custom("custom", 3);
    private String name;
    private int index;
    // 默认为private类型！
    private ApplicationInterfaceTypeEnum(String name, int index) {
        this.name = name;
        this.index = index;
    }
}
// 反编译
public final class ApplicationInterfaceTypeEnum extends Enum {
    public static ApplicationInterfaceTypeEnum[] values() {
        return (ApplicationInterfaceTypeEnum[])$VALUES.clone();
    }

    public static ApplicationInterfaceTypeEnum valueOf(String s){
        return (ApplicationInterfaceTypeEnum)Enum.valueOf(ApplicationInterfaceTypeEnum, s);
    }

    private ApplicationInterfaceTyp【“eEnum(String s, int i, String s1, int j){
        super(s, i);
        name = s1;
        index = j;
    }

    public static final ApplicationInterfaceTypeEnum dubbo;
    public static final ApplicationInterfaceTypeEnum webapp;
    public static final ApplicationInterfaceTypeEnum custom;
    private String name;
    private int index;
    private static final ApplicationInterfaceTypeEnum $VALUES[];

    static {
        dubbo = new ApplicationInterfaceTypeEnum("dubbo", 0, "dubbo", 1);
        webapp = new ApplicationInterfaceTypeEnum("webapp", 1, "webapp", 2);
        custom = new ApplicationInterfaceTypeEnum("custom", 2, "custom", 3);
        $VALUES = (new ApplicationInterfaceTypeEnum[] {
            dubbo, webapp, custom
        });
    }  
}
```

### 7. 反射原理

**优点：**
在运行时获得类的各种内容，进行反编译，对于Java这种先编译再运行的语言，能够让我们很方便的创建灵活的代码，这些代码可以在运行时装配，无需在组件之间进行源代码的链接，更加容易实现面向对象。

**缺点**：

- （1）反射会消耗一定的系统资源，因此，如果不需要动态地创建一个对象，那么就不需要用反射；
- （2）反射调用方法时可以忽略权限检查，因此可能会破坏封装性而导致安全问题。

**第一步获取Class对象**
```
Class stuClass = stu1.getClass();//获取Class对象
Class stuClass2 = Student.class;
Class stuClass3 = Class.forName("fanshe.Student");
```
一般的，我们使用instanceof 关键字来判断是否为某个类的实例。同时我们也可以借助反射中Class对象的isInstance()方法来判断时候为某个类的实例，他是一个native方法。

**第二步获取Class定义方法、属性**

通过反射来生成对象主要有两种方法:
```
// 第一种：
Object str = c.newInstance();


// 第二种：
先通过Class对象获取指定的Constructor对象，再调用Constructor对象的newInstance()方法来创建对象，这种方法可以用指定的构造器构造类的实例。

//获取String的Class对象
Class<?> str = String.class;
//通过Class对象获取指定的Constructor构造器对象
Constructor constructor = c.getConstructor(String.class);
//根据构造器创建实例：
Object obj = constructor.newInstance(“hello reflection”);
```

**new和newInstance()创建对象的区别？**
使用关键字new创建一个类的时候，这个类可以没有被加载。
使用newInstance()方法的时候，就必须保证：1、这个类已经加载；2、这个类已经连接了。而完成上面两个步骤的正是Class的静态方法forName()所完成的，这个静态方法调用了启动类加载器。

**Method获取**

```
public Method getDeclaredMethod(String var1, Class<?>... var2) throws NoSuchMethodException, SecurityException {
    this.checkMemberAccess(1, Reflection.getCallerClass(), true);
    Method var3 = searchMethods(this.privateGetDeclaredMethods(false), var1, var2);
    if (var3 == null) {
        throw new NoSuchMethodException(this.getName() + "." + var1 + argumentTypesToString(var2));
    } else {
        return var3;
    }
}
// 获取所有的定义方法，var1=false
private Method[] privateGetDeclaredMethods(boolean var1) {
    checkInitted();
    // 缓存
    Class.ReflectionData var3 = this.reflectionData();
    Method[] var2;
    if (var3 != null) {
        var2 = var1 ? var3.declaredPublicMethods : var3.declaredMethods;
        if (var2 != null) {
            return var2;
        }
    }
    // JVM中寻找
    var2 = Reflection.filterMethods(this, this.getDeclaredMethods0(var1));
    if (var3 != null) {
        if (var1) {
            var3.declaredPublicMethods = var2;
        } else {
            // 所有方法
            var3.declaredMethods = var2; // 缓存所有方法
        }
    }
    return var2;
}

// 从所有方法数组里面去匹配
private static Method searchMethods(Method[] var0, String var1, Class<?>[] var2) {
    Method var3 = null;
    String var4 = var1.intern();
    for(int var5 = 0; var5 < var0.length; ++var5) {
        Method var6 = var0[var5];
        if (var6.getName() == var4 && arrayContentsEq(var2, var6.getParameterTypes()) && (var3 == null || var3.getReturnType().isAssignableFrom(var6.getReturnType()))) {
            var3 = var6;
        }
    }
    // 返回方法的拷贝
    return var3 == null ? var3 : getReflectionFactory().copyMethod(var3);
}
```
其中privateGetDeclaredMethods方法从缓存或JVM中获取该Class中申明的方法列表，searchMethods方法将从返回的方法列表里找到一个匹配名称和参数的方法对象, 如果找到一个匹配的Method，则重新copy一份返回，即Method.copy()方法。

**Method调用**

获取到指定的方法对象Method之后，就可以调用它的invoke方法了，该方法包含一个**变长参数导致Object数组，基本数据类型自动拆箱与装箱，方法内联**。

invoke实现如下：

```
//[Method.java]
public Object invoke(Object obj, Object... args)
    throws IllegalAccessException, IllegalArgumentException,
       InvocationTargetException {
    if (!override) {
        if (!Reflection.quickCheckMemberAccess(clazz, modifiers)) {
            Class<?> caller = Reflection.getCallerClass();
            checkAccess(caller, clazz, obj, modifiers);
        }
    }
    MethodAccessor ma = methodAccessor;
    if (ma == null) {
        ma = acquireMethodAccessor();
    }
    return ma.invoke(obj, args);
}

private MethodAccessor acquireMethodAccessor() {
    MethodAccessor tmp = null;
    if (root != null) tmp = root.getMethodAccessor();
    if (tmp != null) {
        methodAccessor = tmp;
    } else {
        tmp = reflectionFactory.newMethodAccessor(this);
        setMethodAccessor(tmp);
    }
    return tmp;
}

public MethodAccessor newMethodAccessor(Method method) {
    checkInitted();
    // noInflation默认为false
    if (noInflation && !ReflectUtil.isVMAnonymousClass(method.getDeclaringClass())) {
        return (new MethodAccessorGenerator()).
            generateMethod(method.getDeclaringClass(), 
                method.getName(), 
                method.getParameterTypes(), 
                method.getReturnType(), 
                method.getExceptionTypes(), 
                method.getModifiers());
    } else {
        NativeMethodAccessorImpl acc = new NativeMethodAccessorImpl(method);
        // DelegatingMethodAccessorImpl代理类代理了NativeMethodAccessorImpl类
        DelegatingMethodAccessorImpl res = new DelegatingMethodAccessorImpl(acc);
        acc.setParent(res);
        return res;
    }
}

class NativeMethodAccessorImpl extends MethodAccessorImpl {
    private DelegatingMethodAccessorImpl parent;
    
    public Object invoke(Object var1, Object[] var2) throws IllegalArgumentException, InvocationTargetException {
    // inflationThreshold 默认为15
    if (++this.numInvocations > ReflectionFactory.inflationThreshold() && !ReflectUtil.isVMAnonymousClass(this.method.getDeclaringClass())) {
        // generateMethod方法在生成MethodAccessorImpl对象时，会在内存中生成对应的字节码，并调用ClassDefiner.defineClass创建对应的class对象
        MethodAccessorImpl var3 = (MethodAccessorImpl)(new MethodAccessorGenerator()).generateMethod(this.method.getDeclaringClass(), this.method.getName(), this.method.getParameterTypes(), this.method.getReturnType(), this.method.getExceptionTypes(), this.method.getModifiers());
        this.parent.setDelegate(var3);
    }

    return invoke0(this.method, var1, var2);
}

private static native Object invoke0(Method var0, Object var1, Object[] var2);
```
当delegate调用了15次invoke方法之后，如果继续调用就通过MethodAccessorGenerator类的generateMethod方法生成MethodAccessorImpl对象，并设置为delegate对象，这样下次执行Method.invoke时，就调用新建的MethodAccessor对象的invoke()方法了。

总结一下：
 - Method对象通过MethodAcessor的invoke调用方法
 - 通过反射工厂生成MethodAcessor对象
 - 生成NativeMethodAcessorImpl，最终由DelegatingMethodAccessorImpl代理
 - 调用时先进入的是DelegatingMethodAccessorImpl的invoke方法
 - DelegatingMethodAcessorImpl是代理对象，实质上最终调用的是NativeMethodAcessorImpl的invoke方法
 - 所有的方法反射都是先走NativeMethodAccessorImpl，默认调了15次之后，才生成一个GeneratedMethodAccessorXXX类，生成好之后就会走这个生成的类的invoke方法了
>最后一点调用十五次阈值的原因在于：存在两种MethodAcessor，Native 版本一开始启动快，但是随着运行时间边长，速度变慢。Java 版本一开始加载慢，但是随着运行时间边长，速度变快。正是因为两种存在这些问题，所以第一次加载的时候我们会发现使用的是 NativeMethodAccessorImpl 的实现，而当反射调用次数超过 15 次之后，则使用 MethodAccessorGenerator 生成的 MethodAccessorImpl 对象去实现反射。

参考：【Java方法反射的实现原理】https://blog.csdn.net/w372426096/article/details/82661866

**在Java反射中Class.forName()加载类和使用ClassLoader加载类的区别?**

```
// 类加载器
// ClassLoader.getSystemClassLoader().loadClass("xxx");
public Class<?> loadClass(String var1) throws ClassNotFoundException {
    return this.loadClass(var1, false); // false 不会对类初始化
}

@CallerSensitive
public static Class<?> forName(String className) throws ClassNotFoundException {
    Class<?> caller = Reflection.getCallerClass();
    // true 会对类进行初始化
    return forName0(className, true, ClassLoader.getClassLoader(caller), caller);
}
```

**getClassLoader() 和 getContextClassLoader() 有什么区别?**

- clazz.getClassLoader()返回该类的类加载器，如果是bootstrap加载器加载的类返回Null
- thread.getContextClassLoader()方法返回叫线程上下文类加载器。这个加载器的类型指定的工作交给了线程创建者，创建者在创建线程之后用对应的setContextClassLoader()方法将适合的类加载器设置到线程中，那么线程中的代码就可以通过getContextClassLoader()获取到这个类加载器来加载类或者资源。如果不设置默认是系统类加载器就是AppClassLoader()。

### 8. Java动态代理原理

我们已Retrofit2为例子来说明如何动态代理

```
// 代理接口
public interface GitHubService {
  @GET("users/{user}/repos")
  Call<List<Repo>> listRepos(@Path("user") String user);
}
// 构建模式创建Retrofit对象
Retrofit retrofit = new Retrofit.Builder()
    .baseUrl("https://api.github.com/")
    .build();
GitHubService service = retrofit.create(GitHubService.class);
Call<List<Repo>> repos = service.listRepos("octocat");

// [Retrofit.java]
public <T> T create(final Class<T> service) {
    Utils.validateServiceInterface(service);
    if (validateEagerly) {
      eagerlyValidateMethods(service);
    }
    return (T) Proxy.newProxyInstance(service.getClassLoader(), new Class<?>[] { service },
        new InvocationHandler() {
          private final Platform platform = Platform.get();

          @Override public Object invoke(Object proxy, Method method, @Nullable Object[] args)
              throws Throwable {
            // Object方法例如equals、toString、clone、hashCode等
            if (method.getDeclaringClass() == Object.class) {
              return method.invoke(this, args);
            }
            // Java8接口里面的default方法
            if (platform.isDefaultMethod(method)) {
              return platform.invokeDefaultMethod(method, service, proxy, args);
            }
            ServiceMethod<Object, Object> serviceMethod =
                (ServiceMethod<Object, Object>) loadServiceMethod(method);
            OkHttpCall<Object> okHttpCall = new OkHttpCall<>(serviceMethod, args);
            return serviceMethod.adapt(okHttpCall);
          }
        });
}
```
接下来看看Proxy类的源码**newProxyInstance方法**

```
public static Object newProxyInstance(ClassLoader loader,
    Class<?>[] interfaces, InvocationHandler h) {
            Objects.requireNonNull(h);
    // 拷贝一份接口
    final Class<?>[] intfs = interfaces.clone();
    // 在内存中生成Class字节码
    Class<?> cl = getProxyClass0(loader, intfs);
    try {
        final Constructor<?> cons = cl.getConstructor(constructorParams);
        final InvocationHandler ih = h;
        if (!Modifier.isPublic(cl.getModifiers())) {
            AccessController.doPrivileged(new PrivilegedAction<Void>() {
                public Void run() {
                    cons.setAccessible(true);
                    return null;
                }
            });
        }
        // 反射生成代理类对象
        return cons.newInstance(new Object[]{h});
    }
}

private static Class<?> getProxyClass0(ClassLoader loader,
    Class<?>... interfaces) {
    if (interfaces.length > 65535) {
        throw new IllegalArgumentException("interface limit exceeded");
    }
    // 如果缓存里面有就返回缓存里面的proxyClass
    // 否则通过ProxyClassFactory去创建
    return proxyClassCache.get(loader, interfaces);
}


private static final class ProxyClassFactory
    implements BiFunction<ClassLoader, Class<?>[], Class<?>> {
   
    @Override
    public Class<?> apply(ClassLoader loader, Class<?>[] interfaces) {
        byte[] proxyClassFile = ProxyGenerator.generateProxyClass(
            proxyName, interfaces, accessFlags);
        return defineClass0(loader, proxyName,
            proxyClassFile, 0, proxyClassFile.length);    
        
    }
}    
```
接来下看看内存中的Proxy对象
```
  public final class $Proxy0 extends Proxy implements GitHubService {  
    private static Method m1;  
    private static Method m0;  
    private static Method m3;  
    private static Method m2;  
  
    static {  
        try {  
            m1 = Class.forName("java.lang.Object").getMethod("equals",  
                    new Class[] { Class.forName("java.lang.Object") });  
            m0 = Class.forName("java.lang.Object").getMethod("hashCode",  
                    new Class[0]);  
            m3 = Class.forName("***.GitHubService").getMethod("listRepos",  
                    new Class[0]);  
            m2 = Class.forName("java.lang.Object").getMethod("toString",  
                    new Class[0]);  
        } catch (NoSuchMethodException nosuchmethodexception) {  
            throw new NoSuchMethodError(nosuchmethodexception.getMessage());  
        } catch (ClassNotFoundException classnotfoundexception) {  
            throw new NoClassDefFoundError(classnotfoundexception.getMessage());  
        }  
    }
  
    public $Proxy0(InvocationHandler invocationhandler) {  
        super(invocationhandler);  
    }  
  
    @Override  
    public final boolean equals(Object obj) {  
        try {  
            return ((Boolean) super.h.invoke(this, m1, new Object[] { obj })) .booleanValue();  
        } catch (Throwable throwable) {  
            throw new UndeclaredThrowableException(throwable);  
        }  
    }  
  
    @Override  
    public final int hashCode() {  
        try {  
            return ((Integer) super.h.invoke(this, m0, null)).intValue();  
        } catch (Throwable throwable) {  
            throw new UndeclaredThrowableException(throwable);  
        }  
    }  
  
    public final void listRepos() {  
        try {  
            super.h.invoke(this, m3, null);  
            return;  
        } catch (Error e) {  
        } catch (Throwable throwable) {  
            throw new UndeclaredThrowableException(throwable);  
        }  
    }  
  
    @Override  
    public final String toString() {  
        try {  
            return (String) super.h.invoke(this, m2, null);  
        } catch (Throwable throwable) {  
            throw new UndeclaredThrowableException(throwable);  
        }  
    }  
} 
```

### 9. 注解原理

Java 注解用于为 Java 代码提供元数据。注解的本质就是一个继承了 Annotation 接口的接口

元注解:元注解分别有@Retention、 @Target、 @Document、 @Inherited和@Repeatable（JDK1.8加入）五种
@Retention(RetentionPolicy.SOURCE)，注解仅存在于源码中，在class字节码文件中不包含
@Retention(RetentionPolicy.CLASS)， 默认的保留策略，注解会在class字节码文件中存在，但运行时无法获得
@Retention(RetentionPolicy.RUNTIME)， 注解会在class字节码文件中存在，在运行时可以通过反射获取到
@Target(ElementType.TYPE) 作用接口、类、枚举、注解
@Target(ElementType.FIELD) 作用属性字段、枚举的常量
@Target(ElementType.METHOD) 作用方法

```
@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.TYPE)
public @interface MyTestAnnotation {
    String name() default "mao";
    int age() default 18;
}
```
(1)获取注解属性: Field、Method、Class
```
// [AnnotatedElement.java]
// 是否存在对应 Annotation 对象
boolean isAnnotationPresent(MyTestAnnotation.class)
// 获取 Annotation 对象
public <A extends Annotation> A getAnnotation(Class<A> annotationClass) 
// 获取所有 Annotation 对象数组
public Annotation[] getAnnotations()
```

参考：[Java注解是如何玩转的](https://blog.csdn.net/windrui/article/details/105085749)

- 编译时注解

javac编译源代码的时候，编译器会自动查找所有继承自AbstractProcessor的类，然后调用它们的process方法，通过RoundEnvironment#getElementsAnnotatedWith方法可以获取所有标注某注解的元素，进而执行相关的行为动作。


### 10. 泛型

泛型，即“参数化类型”也就是说在泛型使用过程中，操作的数据类型被指定为一个参数，这种参数类型可以用在类、接口和方法中，分别被称为泛型类、泛型接口、泛型方法。泛型只在编译阶段有效

使用泛型优点：
1. 提高了java的程序安全，在编译的时候检查类安全
2. 所有强制转换都是自动和隐式的，提高代码的重用率

在泛型规范正式发布之前，泛型的程序设计是通过继承来实现的，但是这样子有两个严重的问题：
① 取值的时候需要强制类型转换，否则拿到的都是 Object
② 编译期不会有错误检查

```
List list = new ArrayList();
list.add("aaa"); // 编译没问题
list.add(1);     // 编译没问题
list.add(person);// 编译没问题
list.stream().forEach(v -> {
    // ClassCastException: java.lang.Integer cannot be cast to java.lang.String
    String personX = (String) v;
});
```

1. 泛型类

```
//此处T可以随便写为任意标识，常见的如T、E、K、V等形式的参数常用于表示泛型
//在实例化泛型类时，必须指定T的具体类型
public class Generic<T>{ 
    //key这个成员变量的类型为T,T的类型由外部指定  
    private T key;

    public Generic(T key) { //泛型构造方法形参key的类型也为T，T的类型由外部指定
        this.key = key;
    }

    public T getKey(){ //泛型方法getKey的返回值类型为T，T的类型由外部指定
        return key;
    }
}
//传入的实参类型需与泛型的类型参数类型相同，即为Integer.
Generic<Integer> genericInteger = new Generic<Integer>(123456);
//传入的实参类型需与泛型的类型参数类型相同，即为String.
Generic<String> genericString = new Generic<String>("key_vlaue");

Generic generic = new Generic("111111");
Generic generic1 = new Generic(4444);
```

需要注意的：
 - 泛型的类型参数只能是类类型，不能是简单类型。
 - 不能对确切的泛型类型使用instanceof操作。如下面的操作是非法的，编译时会出错。

2. 泛型接口

```
//定义一个泛型接口
public interface Generator<T> {
    public T next();
}
```

2.1 当实现泛型接口的类，未传入泛型实参时：
```
// 未传入泛型实参时，与泛型类的定义相同，在声明类的时候，需将泛型的声明也一起加到类中
class FruitGenerator<T> implements Generator<T>{
    @Override
    public T next() {
        return null;
    }
}
```

2.2 当实现泛型接口的类，传入泛型实参时：

```
// 在实现类实现泛型接口时，如已将泛型类型传入实参类型，则所有使用泛型的地方都要替换成传入的实参类型
public class FruitGenerator implements Generator<String> {
    private String[] fruits = new String[]{"Apple", "Banana", "Pear"};
    @Override
    public String next() {
        Random rand = new Random();
        return fruits[rand.nextInt(3)];
    }
}
```

3. 泛型方法

```
/**
 * 泛型方法的基本介绍
 * @param tClass 传入的泛型实参
 * @return T 返回值为T类型
 * 说明：
 *     1）public 与 返回值中间<T>非常重要，可以理解为声明此方法为泛型方法。
 *     2）只有声明了<T>的方法才是泛型方法，泛型类中的使用了泛型的成员方法并不是泛型方法。
 *     3）<T>表明该方法将使用泛型类型T，此时才可以在方法中使用泛型类型T。
 *     4）与泛型类的定义一样，此处T可以随便写为任意标识，常见的如T、E、K、V等形式的参数常用于表示泛型。
 */
public <T> T genericMethod(Class<T> tClass)throws InstantiationException ,
  IllegalAccessException{
        T instance = tClass.newInstance();
        return instance;
}
```

通配符
 - <?> 无限定的通配符。是让泛型能够接受未知类型的数据
 - < ? extends E>有上限的通配符。能接受指定类及其子类类型的数据，E就是该泛型的上边界
 - <? super E>有下限的通配符。能接受指定类及其父类类型的数据,E就是该泛型的下边界

参考[10 道 Java 泛型面试题](https://cloud.tencent.com/developer/article/1033693)
[Java 泛型概念相关面试汇总](http://www.360doc.com/content/19/0816/12/58006001_855269033.shtml)

### 11. 异常

```
public class Throwable implements Serializable {}
public class Error extends Throwable {}
public class Exception extends Throwable {}
```

<img src="C:\yudesong\blog\Typora\_posts\Java基础部分复习\2017020710541430.png" style="zoom:50%;" />

**Throwable：** 有两个重要的子类：**Exception（异常）**和 **Error（错误）**，二者都是 Java 异常处理的重要子类，各自都包含大量子类。异常和错误的区别是：异常能被程序本身可以处理，错误是无法处理。

**Error（错误）**:是程序无法处理的错误，表示运行应用程序中较严重问题。大多数错误与代码编写者执行的操作无关，而表示代码运行时 JVM（Java 虚拟机）出现的问题。例如，Java虚拟机运行错误（Virtual MachineError），当 JVM 不再有继续执行操作所需的内存资源时，将出现 OutOfMemoryError。这些异常发生时，Java虚拟机（JVM）一般会选择线程终止。这些错误表示故障发生于虚拟机自身、或者发生在虚拟机试图执行应用时，如Java虚拟机运行错误（Virtual MachineError）、类定义错误（NoClassDefFoundError）等。这些错误是不可查的，因为它们在应用程序的控制和处理能力之 外，而且绝大多数是程序运行时不允许出现的状况。对于设计合理的应用程序来说，即使确实发生了错误，本质上也不应该试图去处理它所引起的异常状况。在 Java中，错误通过Error的子类描述。 

**Exception（异常）**:是程序本身可以处理的异常。Exception 类有一个重要的子类 RuntimeException。RuntimeException 类及其子类表示“JVM 常用操作”引发的错误。例如，若试图使用空值对象引用、除数为零或数组越界，则分别引发运行时异常（NullPointerException、ArithmeticException）和 ArrayIndexOutOfBoundException。

Exception（异常）分两大类：运行时异常和非运行时异常(编译异常)。程序中应当尽可能去处理这些异常。

 - 1.运行时异常：都是RuntimeException类及其子类异常，如NullPointerException(空指针异常)、IndexOutOfBoundsException(下标越界异常)等，这些异常是不检查异常，程序中可以选择捕获处理，也可以不处理。这些异常一般是由程序逻辑错误引起的，程序应该从逻辑角度尽可能避免这类异常的发生。运行时异常的特点是Java编译器不会检查它，也就是说，当程序中可能出现这类异常，即使没有用try-catch语句捕获它，也没有用throws子句声明抛出它，也会编译通过。 
 - 2.非运行时异常 （编译异常）：是RuntimeException以外的异常，类型上都属于Exception类及其子类。从程序语法角度讲是必须进行处理的异常，如果不处理，程序就不能编译通过。如IOException、SQLException等以及用户自定义的Exception异常，一般情况下不自定义检查异常。

问题1：JAVA中try、catch、finally带return的执行顺序总结？

- finally中的代码总会被执行。

- 当try、catch中有return时，也会执行finally。return的时候，要注意返回值的类型，是否受到finally中代码的影响。

- finally中有return时，会直接在finally中退出，导致try、catch中的return失效。

[参考链接](https://www.cnblogs.com/pcheng/p/10968841.html)

**小知识：**

- 异常对象是如何创建的？

异常实例的构造十分昂贵。这是由于在构造异常实例时，Java 虚拟机便需要生成该异常的栈轨迹（stack trace）。该操作会逐一访问当前线程的 Java 栈帧，并且记录下各种调试信息，包括栈帧所指向方法的名字，方法所在的类名、文件名，以及在代码中的第几行触发该异常。

- JVM是如何捕获异常的？

在编译生成的字节码中，每个方法都附带一个异常表。异常表中的每一个条目代表一个异常处理器，并且由 from 指针、to 指针、target 指针以及所捕获的异常类型构成。这些指针的值是字节码索引（bytecode index，bci），用以定位字节码。
其中，from 指针和 to 指针标示了该异常处理器所监控的范围，例如 try 代码块所覆盖的范围。target 指针则指向异常处理器的起始位置，例如 catch 代码块的起始位置。

当程序触发异常时，Java 虚拟机会从上至下遍历异常表中的所有条目。当触发异常的字节码的索引值在某个异常表条目的监控范围内，Java 虚拟机会判断所抛出的异常和该条目想要捕获的异常是否匹配。如果匹配，Java 虚拟机会将控制流转移至该条目 target 指针指向的字节码。
如果遍历完所有异常表条目，Java 虚拟机仍未匹配到异常处理器，那么它会弹出当前方法对应的 Java 栈帧，并且在调用者（caller）中重复上述操作。在最坏情况下，Java 虚拟机需要遍历当前线程 Java 栈上所有方法的异常表。

- finally是如何运行的？

finally 代码块的编译比较复杂。当前版本 Java 编译器的做法，是复制 finally 代码块的内容，分别放在 try-catch 代码块所有正常执行路径以及异常执行路径的出口中。

### 12. 拷贝 clone

- 浅拷贝：对基本数据类型进行值传递，对引用数据类型进行引用传递般的拷贝，此为浅拷贝。
- 深拷贝：对基本数据类型进行值传递，对引用数据类型，创建一个新的对象，并复制其内容，此为深拷贝。

**问题 1 ：不通过构造函数也能创建对象吗？**
1、用new语句创建对象，这是最常见的创建对象的方法。
2、运用反射手段,调用java.lang.Class或者java.lang.reflect.Constructor类的newInstance()实例方法。
**3、调用对象的clone()方法。**
**4、运用反序列化手段，调用java.io.ObjectInputStream对象的 readObject()方法。**

**问题 2 ：不通过构造函数也能创建对象吗？**

如果一个类里面，又引用其他的类，其他的类又有引用别的类，那么想要深度拷贝必须所有的类及其引用的类都得实现Cloneable接口，重写clone方法，这样以来非常麻烦，简单的方法是让所有的对象实现序列化接口（Serializable），然后通过序列化反序列化的方法来深度拷贝对象。

```
//将对象序列化成为流，因为写在流是对象里的一个拷贝
//而原始对象扔在存在JVM中，所以利用这个特性可以实现深拷贝
ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
ObjectOutputStream objectOutputStream = new ObjectOutputStream(byteArrayOutputStream);
objectOutputStream.writeObject(this);

//将流序列化为对象
ByteArrayInputStream byteArrayInputStream = new ByteArrayInputStream(byteArrayOutputStream.toByteArray());
ObjectInputStream objectInputStream = new ObjectInputStream(byteArrayInputStream);
dog = (Dog) objectInputStream.readObject();
```

### 13. 序列化

 - 序列化：将对象写入到IO流中
 - 反序列化：从IO流中恢复对象
 - 意义：序列化机制允许将实现序列化的Java对象转换位字节序列，这些字节序列可以保存在磁盘上，或通过网络传输，以达到以后恢复成原来的对象。序列化机制使得对象可以脱离程序的运行而独立存在。

(1) 普通序列化
```
// 序列化
ObjectOutputStream oos = new ObjectOutputStream(new FileOutputStream("object.txt"))) {
Person person = new Person("yudesong", 31);
oos.writeObject(person);
// 反序列化
ObjectInputStream ois = new ObjectInputStream(new FileInputStream("object.txt"))) {
Person brady = (Person) ois.readObject();
```

(2) 成员是引用的序列化
如果一个可序列化的类的成员不是基本类型，也不是String类型，那这个引用类型也必须是可序列化的；否则，会导致此类不能序列化。

(3) 序列化保存的是对象的状态，静态变量属于类的状态，因此 序列化并不保存静态变量

(4) 可选的自定义序列化
有些时候，我们有这样的需求，某些属性不需要序列化。使用transient关键字选择不需要序列化的字段。

总结：
1. 所有需要网络传输的对象都需要实现序列化接口，通过建议所有的javaBean都实现Serializable接口。
2. 对象的类名、实例变量（包括基本类型，数组，对其他对象的引用）都会被序列化；方法、类变量、transient实例变量都不会被序列化。
3. 如果想让某个变量不被序列化，使用transient修饰。
4. 序列化对象的引用类型成员变量，也必须是可序列化的，否则，会报错。
5. 反序列化时必须有序列化对象的class文件。
6. 当通过文件、网络来读取序列化后的对象时，必须按照实际写入的顺序读取。
7. 单例类序列化，需要重写readResolve()方法；否则会破坏单例原则。
8. 同一对象序列化多次，只有第一次序列化为二进制流，以后都只是保存序列化编号，不会重复序列化。
9. 建议所有可序列化的类加上serialVersionUID 版本号，方便项目升级。

transient修饰的变量是临时变量吗？

答案：对。

一旦变量被transient修饰，变量将不再是对象持久化的一部分，该变量内容在序列化后无法获得访问。

transient关键字只能修饰变量，而不能修饰方法和类。注意，本地变量是不能被transient关键字修饰的。变量如果是用户自定义类变量，则该类需要实现SERIALIZABLE接口。

被transient关键字修饰的变量不再能被序列化，一个静态变量不管是否被transient修饰，均不能被序列化。

参考[java序列化，看这篇就够了](https://www.cnblogs.com/9dragon/p/10901448.html)

### 14 IO

**问题 1、Java 中有几种类型的流？**

 - 按照流的方向：`输入流（inputStream）`和 `输出流（outputStream）`
 - 按照实现功能分：节点流（可以从或向一个特定的地方（节点）读写数据。如 FileReader）和处理流（是对一个已存在的流的连接和封装，通过所封装的流的功能调用实现数据读写。如 BufferedReader。处理流的构造方法总是要带一个其他的流对象做参数。一个流对象经过其他流的多次包装，称为流的链接。）
 - 按照处理数据的单位： 字节流和字符流。字节流继承于 InputStream 和 OutputStream， 字符流继承于InputStreamReader 和 OutputStreamWriter 。

**问题 2、字节流如何转为字符流？**

字节输入流转字符输入流通过 InputStreamReader 实现，该类的构造函数可以传入 InputStream 对象。

字节输出流转字符输出流通过 OutputStreamWriter 实现，该类的构造函数可以传入 OutputStream 对象。

**问题 3、字节流和字符流的区别？**

字节流读取的时候，读到一个字节就返回一个字节；字符流使用了字节流读到一个或多个字节（中文对应的字节数是两个，在 UTF-8 码表中是 3 个字节）时。先去查指定的编码表，将查到的字符返回。字节流可以处理所有类型数据，如：图片，MP3，AVI视频文件，而字符流只能处理字符数据。只要是处理纯文本数据，就要优先考虑使用字符流，除此之外都用字节流。字节流主要是操作 byte 类型数据，以 byte 数组为准，主要操作类就是 OutputStream、InputStream字符流处理的单元为 2 个字节的 Unicode 字符，分别操作字符、字符数组或字符串，而字节流处理单元为 1 个字节，操作字节和字节数组。所以字符流是由 Java 虚拟机将字节转化为 2 个字节的 Unicode 字符为单位的字符而成的，所以它对多国语言支持性比较好！如果是音频文件、图片、歌曲，就用字节流好点，如果是关系到中文（文本）的，用字符流好点。在程序中一个字符等于两个字节，java 提供了 Reader、Writer 两个专门操作字符流的类。

参考：Java-IO流： https://blog.csdn.net/sinat_37064286/article/details/86537354

### 15 集合框架

![](https://www.runoob.com/wp-content/uploads/2014/01/2243690-9cd9c896e0d512ed.gif)

**问题一： Vector和ArrayList**

 - Vector是线程安全的，ArrayList是不安全的。
 - Vector扩容新增长度为原来的一倍，Arraylist扩容新增长度为原来的一半。
 - ArrayList创建的默认大小为0，Vector创建时的默认大小是10。
 - ArrayList 和Vector是采用数组方式存储数据，此数组元素数大于实际存储的数据以便增加和插入元素，都允许直接序号索引元素，但是插入数据要涉及到数组元素移动等内存操作，所以索引数据快，插入数据慢，Vector由于使用了synchronized方法（线程安全）所以性能上比ArrayList要差，LinkedList使用双向链表实现存储，按序号索引数据需要进行向前或向后遍历，但是插入数据时只需要记录本项的前后项即可，所以插入数度较快。

**问题二：ArrayList和LinkedList**

 - ArrayList是实现了基于动态数组的数据结构，LinkedList基于链表的数据结构。
 - 对于随机访问get和set，ArrayList觉得优于LinkedList，因为LinkedList要移动指针。
 - 对于新增和删除操作add和remove，LinedList比较占优势，因为ArrayList要移动数据。 这一点要看实际情况的。若只对单条数据插入或删除，ArrayList的速度反而优于LinkedList。但若是批量随机的插入删除数据，LinkedList的速度大大优于ArrayList. 因为ArrayList每插入一条数据，要移动插入点及之后的所有数据。

**问题三：HashMap与TreeMap**

 - HashMap通过hashcode对其内容进行快速查找，而TreeMap（红黑树）中所有的元素都保持着某种固定的顺序，如果你需要得到一个有序的结果你就应该使用TreeMap（HashMap中元素的无序的）
 - 在Map 中插入、删除和定位元素，HashMap是最好的选择。但如果您要按自然顺序或自定义顺序遍历键，那么TreeMap会更好。使用HashMap要求添加的键类明确定义了hashCode()和 equals()的实现
 - 与 HashMap 不同， TreeMap 的底层就是一颗红黑树，它的 containsKey , get , put and remove 方法的时间复杂度是 log(n) ，并且它是按照 key 的自然顺序（或者指定排序）排列，与 LinkedHashMap 不同， LinkedHashMap 保证了元素是按照插入的顺序排列
 - LinkedHashMap 拥有 HashMap 的所有特性，它比 HashMap 多维护了一个双向链表，因此可以按照插入的顺序从头部或者从尾部迭代，是有序的，不过因为比 HashMap 多维护了一个双向链表，它的内存相比而言要比 HashMap 大，并且性能会差一些，但是如果需要考虑到元素插入的顺序的话， LinkedHashMap 不失为一种好的选择

**问题四：HashTable与HashMap**
 - Hashtable是线程安全的，也就是说是同步的，而HashMap是线程序不安全的，不是同步的
 - HashMap允许存在一个为null的key，多个为null的value 
 - hashtable的key和value都不允许为null

**问题五：快速失败 & 安全失败**

>1.【快速失败】
>在用迭代器遍历一个集合对象时，如果遍历过程中对集合对象的内容进行了修改（增加、删除、修改），则会抛出ConcurrentModificationException。

原理：迭代器在遍历时直接访问集合中的内容，并且在遍历过程中使用一个 modCount 变量。集合在被遍历期间如果内容发生变化，就会改变modCount的值。每当迭代器使用hashNext()/next()遍历下一个元素之前，都会检测modCount变量是否为expectedmodCount值，是的话就返回遍历；否则抛出异常，终止遍历。

注意：这里异常的抛出条件是检测到 (modCount != expectedmodCount) 这个条件。如果集合发生变化时修改modCount值刚好又设置为了expectedmodCount值，则异常不会抛出。因此，不能依赖于这个异常是否抛出而进行并发操作的编程，这个异常只建议用于检测并发修改的bug。

*场景：java.util包下的集合类都是快速失败的，不能在多线程下发生并发修改（迭代过程中被修改）。*

>2.【安全失败】
>采用安全失败机制的集合容器，在遍历时不是直接在集合内容上访问的，而是先复制原有集合内容，在拷贝的集合上进行遍历。

原理：由于迭代时是对原集合的拷贝进行遍历，所以在遍历过程中对原集合所作的修改并不能被迭代器检测到，所以不会触发ConcurrentModificationException。

缺点：基于拷贝内容的优点是避免了ConcurrentModificationException，但同样地，迭代器并不能访问到修改后的内容，即：迭代器遍历的是开始遍历那一刻拿到的集合拷贝，在遍历期间原集合发生的修改迭代器是不知道的。

*场景：java.util.concurrent包下的容器都是安全失败，可以在多线程下并发使用，并发修改。*

**问题六：Java线程安全的集合**
CopyOnWriteArrayList:
add()在添加集合的时候加上了锁，保证了同步，避免了多线程写的时候会Copy出N个副本出来。
get()没有加锁，其实是返回旧数组元素，有可能get的还是旧元素。
优缺点：耗内存（集合复制）、实时性不高、合适读多写少场景


Collections包装方法：
1. Collections.synchronizedList
2. Collections.synchronizedSet
3. Collections.synchronizedMap

List.forEach方法是Java 8新增的一个方法，主要目的还是用于让List来支持Java 8的新特性：Lambda表达式。由于forEach方法是List的一个方法，所以不同于在List外遍历List，forEach方法相当于List自身遍历的方法，所以它可以自由控制是否线程安全。

参考：https://www.cnblogs.com/wucao/p/5350461.html


## 二、 Java 中级部分

### 2.1 Object对象

```
public final native Class<?> getClass();
public native int hashCode();
public boolean equals(Object obj) {
    return (this == obj);
}
protected native Object clone() 
public final native void notify();
public final native void notifyAll();
public final void wait()
protected void finalize() // Java9中finalize方法已经被废弃。不能保证每次都调用
```

[1. JDK源码之Object类详解](https://blog.csdn.net/u012598107/article/details/74011749)

![](https://img-blog.csdnimg.cn/20191228164657723.png?x-oss-process=image/watermark,type_ZmFuZ3poZW5naGVpdGk,shadow_10,text_aHR0cHM6Ly9ibG9nLmNzZG4ubmV0L2xpbWVPcmFjbGU=,size_16,color_FFFFFF,t_70)

Java中每一个对象都将具有**finalize**这种行为，其具体调用时机在：JVM准备对此对形象所占用的内存空间进行垃圾回收前，将被调用。由此可以看出，此方法并不是由我们主动去调用的。

System.gc()用于强制进行终结动作。 如果finalize方法抛出未捕获的异常，该异常被忽略，并终止对象的回收。

### 2.2 synchronized 关键字

- **独占锁**是一种悲观锁，synchronized就是一种独占锁，会导致其它所有需要锁的线程挂起，等待持有锁的线程释放锁。
- **乐观锁**就是，每次不加锁而是假设没有冲突而去完成某项操作，如果因为冲突失败就重试，直到成功为止。乐观锁用到的机制就是CAS，Compare and Swap。

#### 2.2.1 基本使用

Synchronized是Java中解决并发问题的一种最常用的方法，也是最简单的一种方法。Synchronized的作用主要有三个：
 - 原子性：确保线程互斥的访问同步代码；
 - 可见性：保证共享变量的修改能够及时可见，其实是通过Java内存模型中的 “对一个变量unlock操作之前，必须要同步到主内存中；如果对一个变量进行lock操作，则将会清空工作内存中此变量的值，在执行引擎使用此变量前，需要重新从主内存中load操作或assign操作初始化变量值” 来保证的；
 - 有序性：有效解决重排序问题，即 “一个unlock操作先行发生(happen-before)于后面对同一个锁的lock操作”；

Synchronized总共有三种用法：
 - 当synchronized作用在实例方法时，监视器锁（monitor）便是对象实例（this）；
 - 当synchronized作用在静态方法时，监视器锁（monitor）便是对象的Class实例，因为Class数据存在于永久代，因此静态方法锁相当于该类的一个全局锁；
 - 当synchronized作用在某一个对象实例时，监视器锁（monitor）便是括号括起来的对象实例；

synchronized 修饰代码块其底层实现是通过 monitorenter & monitorexit 标志代码块为同步代码块。
synchronized 修饰方法其底层实现，通过 ACC_SYNCHRONIZED 标志方法是同步方法。

![](https://img-blog.csdnimg.cn/20200206232455228.png?)

**每个对象都是一个监视器锁(monitor)，当monitor被占用时就会处于锁定状态，线程执行monitorenter指令时尝试获取monitor的所有权：**

- 如果monitor的进入数为0，则该线程进入monitor，然后将进入数设置为1，该线程即为monitor的所有者；
- 如果线程已经占有该monitor，只是重新进入，则进入monitor的进入数加1；
- 如果其他线程已经占用了monitor，则该线程进入阻塞状态，直到monitor的进入数为0，再重新尝试获取monitor的所有权；

monitorexit: 执行monitorexit的线程必须是锁对象所对应的monitor对象的所有者。指令执行时，monitor的进入数减1，如果减1后进入数为0，那线程退出monitor，不再是这个monitor的所有者。其他被这个monitor阻塞的线程可以尝试去获取这个monitor的所有权。发生异常时也会执行该指令。

#### 2.2.2 同步原理

synchronized给出的答案是在软件层面依赖JVM，而j.u.c.Lock给出的答案是在硬件层面依赖特殊的CPU指令。

![](C:\yudesong\blog\Typora\_posts\Java基础部分复习\4491294-e3bcefb2bacea224.png)

参考一：[Java并发编程(三) : synchronized底层原理、优化Monitor重量级锁、轻量级锁、自旋锁(优化重量级锁竞争)、偏向锁](https://blog.csdn.net/m0_37989980/article/details/111408759)
参考二：[深入分析Synchronized原理(阿里面试题)](https://www.cnblogs.com/aspirant/p/11470858.html)
参考三：[Object o = new Object()占用了多少个字节？](https://zhuanlan.zhihu.com/p/324517296)
参考四：[ReentrantLock和synchronized的性能对比](https://developer.aliyun.com/article/48612)

**锁膨胀**：

- 调用对象的hashCode方法的时候
- 轻量级锁自旋无法获取锁的时候，膨胀升级为重量级锁

### 2.3 volatile 关键字

一个字段被volatile修饰，Java的内存模型确保所有的线程看到的这个变量值是一致的，但是它并不能保证多线程的原子操作。这就是所谓的线程可见性。我们要知道他是不能保证原子性的。

**底层原理：**有volatile修饰的共享变量进行写操作的时候会多出Lock前缀的指令，该指令在多核处理器下会引发两件事情。

 - 将当前处理器缓存行数据刷写到系统主内存。
 - 这个刷写回主内存的操作会使其他CPU缓存的该共享变量内存地址的数据无效。

这样就保证了多个处理器的缓存是一致的，对应的处理器发现自己缓存行对应的内存地址被修改，就会将当前处理器缓存行设置无效状态，当处理器对这个数据进行修改操作的时候会重新从主内存中把数据读取到缓存里。

**1. 保证内存可见性**

<img src="C:\yudesong\blog\Typora\_posts\Java基础部分复习\20190609232638231.png" style="zoom:80%;" />

 - 总线加锁：是对整个内存进行加锁，在一个核心对一个数据进行修改的过程中，其他的核心也无法修改内存中的其他数据，这样对导致CPU处理性能严重下降。
 - MESI: 缓存一致性协议

volatile可见性是通过汇编加上Lock前缀指令，触发底层的MESI缓存一致性协议来实现的。
***当然，MESI也会有失效的时候，缓存的最小单元是缓存行，如果当前的共享数据的长度超过一个缓存行的长度的时候，就会使MESI协议失败，此时的话就会触发总线加锁的机制，第一个线程cpu拿到这个x的时候，其他的线程都不允许去获取这个x的值。***

![](C:\yudesong\blog\Typora\_posts\Java基础部分复习\MESI缓存一致性原理.png)

**2. 禁止指令重排序**

在Java内存模型中，允许编译器和处理器对指令进行重排序，但是重排序过程不会影响到单线程程序的执行，却会影响到多线程并发执行的正确性。

下面就来具体介绍下**happens-before原则**（先行发生原则）：
 - 程序次序规则：一个线程内，按照代码顺序，书写在前面的操作先行发生于书写在后面的操作
 - 锁定规则：一个unLock操作先行发生于后面对同一个锁额lock操作
 - volatile变量规则：对一个变量的写操作先行发生于后面对这个变量的读操作
 - 传递规则：如果操作A先行发生于操作B，而操作B又先行发生于操作C，则可以得出操作A先行发生于操作C
 - 线程启动规则：Thread对象的start()方法先行发生于此线程的每个一个动作
 - 线程中断规则：对线程interrupt()方法的调用先行发生于被中断线程的代码检测到中断事件的发生
 - 线程终结规则：线程中所有的操作都先行发生于线程的终止检测，我们可以通过Thread.join()方法结束、Thread.isAlive()的返回值手段检测到线程已经终止执行
 - 对象终结规则：一个对象的初始化完成先行发生于他的finalize()方法的开始

```
public static Singleton getInstance() {
    if (instance == null) {
        synchronized (Singleton.class) {
            if (instance == null) {
                instance = new Singleton(); //[1] 不是原子操作
            }
        }
    }
    return instance;
}
```
[1]这行代码并不是原子操作，其在JVM中被分为如下三个阶段执行：
 - 为instance分配内存
 - 初始化instance
 - 将instance变量指向分配的内存空间

由于JVM可能存在重排序，上述的二三步骤没有依赖的关系，可能会出现先执行第三步，后执行第二步的情况。也就是说可能会出现instance变量还没初始化完成，其他线程就已经判断了该变量值不为null，结果返回了一个没有初始化完成的半成品的情况。而加上volatile关键字修饰后，可以保证instance变量的操作不会被JVM所重排序，每个线程都是按照上述一二三的步骤顺序的执行，这样就不会出现问题。

 - 内存屏障

volatile有序性是通过内存屏障实现的，通过插入内存屏障禁止在内存屏障前后的指令执行重排序优化

**3. 不保证原子性**

- 原子性：对任意单个volatile变量的读/写具有原子性，但类似于volatile++这种复合操作不具有原子性。

```
//线程1
boolean stop = false;
while(!stop){
    doSomething();
}
 
//线程2
stop = true;
```

对变量stop 加不加volatile的区别？

但是：保障 long/double 型变量读写操作的原子性

在 Java 语言中， 对 long 型和 double 型以外的任何类型的变量的写操作都是原子操作。考虑到某些 32 位 Java 虚拟机上对 long/double 型变量进行的写操作可能不具有原子性，Java 语言规范特别地规定对 long/double 型 volatile 变量的写操作和读操作也具有原子性。

**问题1：Java 中能创建 volatile 数组吗？**

能，Java 中可以创建 volatile 类型数组，不过只是一个指向数组的引用，而不是整个数组。我的意思是，如果改变引用指向的数组，将会受到 volatile 的保护，但是如果多个线程同时改变数组的元素，volatile 标示符就不能起到之前的保护作用了。

参考：[volatile原理解析](https://www.cnblogs.com/fanguangdexiaoyuer/p/10743619.html)

### 2.4 LockSupport中的park与unpark原理？

park()用于挂起当前线程，如果许可可用，会立马返回，并消费掉许可。
unpark()本身就是发放许可，并通知等待的线程，已经可以结束等待了。

 - wait和notify都是Object中的方法,在调用这两个方法前必须先获得锁对象，但是park不需要获取某个对象的锁就可以锁住线程。
 - notify只能随机选择一个线程唤醒，无法唤醒指定的线程，unpark却可以唤醒一个指定的线程。
 - LockSuport主要是针对Thread进进行阻塞处理，可以指定阻塞队列的目标对象，每次可以指定具体的线程唤醒。

源码参考：[LockSupport中的park与unpark原理](https://cloud.tencent.com/developer/article/1460321)

### 2.5 Java中的四种引用

- **强引用** ： 如果一个对象是强引用，`GC`不会回收该对象（**在该对象可达时**），就算发生内存溢出也不会回收该对象。一般手动`new`出来的对象都是强引用
 - **软引用** ： 如果堆内存空间充足，则一般GC时不会回收软引用对象，只有在**堆内存空间不足**的时候才会回收软引用内存空间的对象。使用场景：（和弱引用相同的作用）一般可以用作本地缓存，防止缓存中的数据量太大导致内存溢出
 - **弱引用**： 无论堆内存空间是否充足，在每次GC的时候都可能会对弱引用对象进行回收
 - **虚引用**： 虚引用，正如其名，对一个对象而言不会对对象的生命周期产生任何影响，这个引用形同虚设，有和没有一样，简单来说虚引用就相当于没有引用。它的作用就是在GC的时候会发出一个系统通知

### 2.6 WeakHashMap内存泄漏

**WeakHashMap**中的**key是弱引用**，如果再使用之后没有及时remove掉这个key，那么当GC时key就可能会被回收，导致key对应的value对象占用的内存无法回收进而导致内存泄漏，如果有大量的key可能会导致内存溢出、频繁FullGC等问题。

### 2.7 CAS

CAS：Compare and Swap，即比较再交换。CAS需要有3个操作数：内存地址V，旧的预期值A，即将要更新的目标值B。其实在操作系统底层是对应着一条汇编指令：cmpxchg。 系统认为单处理器的环境没有必要添加lock前缀，只有在多核情况下才会添加lock前缀，因为lock会导致性能下降。

intel手册对lock前缀的说明如下：
1. 确保对内存的读-改-写操作原子执行，在Pentium及之前的处理器中，**带有lock前缀的指令在执行期间会锁住总线**，使得其它处理器暂时无法通过总线访问内存，很显然，这个开销很大。在新的处理器中，Intel使用缓存锁定来保证指令执行的原子性。**缓存锁**定将大大降低lock前缀指令的执行开销。
2. 禁止该指令与之前和之后的读和写指令重排序。
3. 把写缓冲区中的所有数据刷新到内存中。

CAS的缺点：CAS虽然很高效的解决了原子操作问题，但是CAS仍然存在三大问题。
 - 循环时间长开销很大 ：CAS 通常是配合无限循环一起使用，如果 CAS 长时间一直不成功，可能会给 CPU 带来很大的开销。
 - 只能保证一个变量的原子操作： 但是我们可以通过以下两种办法来解决：1）使用互斥锁来保证原子性；2）将多个变量封装成对象，通过 AtomicReference 来保证原子性。
 - ABA问题： 如果需要解决ABA问题，可以使用AtomicStampedReference，它可以通过控制变量值的版本来保证CAS的正确性、用传统的互斥同步可能会比原子类更高效。

小问题：AtomicInteger 为什么要将value 设置为volatile ？

> volatile int value

```
AtomicReference<V>{
	private volatile V value;
}
```

###  2.8 wait() 与 sleep()区别？yield() ？ join()？

 - 调用后线程进入 waiting 状态。
 - wait() 释放锁，sleep() 没有释放锁。
 - 调用 wait() 后需要调用 notify() 或 notifyAll() 方法唤醒线程。
 - wait() 方法声明在 Object 中，sleep() 方法声明在 Thread 中。

**yield**：就是说当一个线程使用了这个方法之后，它就会把自己CPU执行的时间让掉，让自己或者其它的线程运行。**目的是让相同优先级的线程之间能适当的轮转执行**
**join**： 在线程 B 中调用了线程 A 的 Join()方法，直到线程 A 执行完毕后，才会继续执行线程 B。可以保证线程的顺序执行。`阻塞当前调用join方法的线程，在线程A运行结束的时候，有JVM去调用notifyAll方法`

参考[Java多线程系列--“基础篇”08之 join()](https://www.cnblogs.com/skywang12345/p/3479275.html)

###  2.9  Runnable 和 Callable 比较

- 方法签名不同， void Runnable.run() , V Callable.call() throws Exception
- 是否允许有返回值， Callable 允许有返回值
- 是否允许抛出异常， Callable 允许抛出异常。
- 提交任务方式， Callable 使用 Future submit(Callable task) 返回 Future 对象，调用其 get() 方法可以获得返回值， - Runnable 使用 void execute(Runnable command) 。

### 2.10 ThreadLocal 

ThreadLocal是一个线程内部的数据存储类，通过它可以在指定的线程中存储数据，而且只有在指定的线程里才能获取到存储的数据，对于其他线程来说是获取不到的。ThreadLocal适用于变量在线程间隔离而在方法或类间共享的场景。

参考[ThreadLocal花十分钟就能搞定](https://blog.csdn.net/Baisitao_/article/details/100063561)

### 2.11 Java线程的几种状态及切换 

Java中线程的状态分为6种。
>1. 初始(NEW)：新创建了一个线程对象，但还没有调用start()方法。
>2. 运行(RUNNABLE)：Java线程中将就绪（ready）和运行中（running）两种状态笼统的称为“运行”。
线程对象创建后，其他线程(比如main线程）调用了该对象的start()方法。该状态的线程位于可运行线程池中，等待被线程调度选中，获取CPU的使用权，此时处于就绪状态（ready）。就绪状态的线程在获得CPU时间片后变为运行中状态（running）。
>3. 阻塞(BLOCKED)：表示线程阻塞于锁。
>4. 等待(WAITING)：进入该状态的线程需要等待其他线程做出一些特定动作（通知或中断）。
>5. 超时等待(TIMED_WAITING)：该状态不同于WAITING，它可以在指定的时间后自行返回。
>6. 终止(TERMINATED)：表示该线程已经执行完毕。

#### 2.11.1  一、线程的状态图

![](https://img-blog.csdnimg.cn/20181120173640764.jpeg?x-oss-process=image/watermark,type_ZmFuZ3poZW5naGVpdGk,shadow_10,text_aHR0cHM6Ly9ibG9nLmNzZG4ubmV0L3BhbmdlMTk5MQ==,size_16,color_FFFFFF,t_70)

#### 2.11.2 二、状态详细说明

**1. 初始状态(NEW)**
实现Runnable接口和继承Thread可以得到一个线程类，new一个实例出来，线程就进入了初始状态。

**2. 就绪状态(RUNNABLE之READY)** : 就绪状态只是说你资格运行，调度程序没有挑选到你，你就永远是就绪状态。

 - 调用线程的start()方法，此线程进入就绪状态。
 - 当前线程sleep()方法结束，其他线程join()结束，等待用户输入完毕，某个线程拿到对象锁，这些线程也将进入就绪状态。
 - 当前线程时间片用完了，调用当前线程的yield()方法，当前线程进入就绪状态。
 - 锁池里的线程拿到对象锁后，进入就绪状态。

**2. 运行中状态(RUNNABLE之RUNNING)**
线程调度程序从可运行池中选择一个线程作为当前线程时线程所处的状态。这也是线程进入运行状态的唯一的一种方式。

**3. 阻塞状态(BLOCKED)**
阻塞状态是线程阻塞在进入synchronized关键字修饰的方法或代码块(获取锁)时的状态。

**4. 等待(WAITING)**
处于这种状态的线程不会被分配CPU执行时间，它们要等待被显式地唤醒，否则会处于无限期等待的状态。

**5. 超时等待(TIMED_WAITING)**
处于这种状态的线程不会被分配CPU执行时间，不过无须无限期等待被其他线程显示地唤醒，在达到一定时间后它们会自动唤醒。

**6. 终止状态(TERMINATED)**
当线程的run()方法完成时，或者主线程的main()方法完成时，我们就认为它终止了。这个线程对象也许是活的，但是它已经不是一个单独执行的线程。线程一旦终止了，就不能复生。
在一个终止的线程上调用start()方法，会抛出java.lang.IllegalThreadStateException异常。

**几个方法的比较**

 - Thread.sleep(long millis)，一定是当前线程调用此方法，当前线程进入TIMED_WAITING状态，但不释放对象锁，millis后线程自动苏醒进入就绪状态。作用：给其它线程执行机会的最佳方式。
 - Thread.yield()，一定是当前线程调用此方法，当前线程放弃获取的CPU时间片，但不释放锁资源，由运行状态变为就绪状态，让OS再次选择线程。作用：让相同优先级的线程轮流执行，但并不保证一定会轮流执行。实际中无法保证yield()达到让步目的，因为让步的线程还有可能被线程调度程序再次选中。Thread.yield()不会导致阻塞。该方法与sleep()类似，只是不能由用户指定暂停多长时间。
 - thread.join()/thread.join(long millis)，当前线程里调用其它线程t的join方法，当前线程进入WAITING/TIMED_WAITING状态，当前线程不会释放已经持有的对象锁。线程t执行完毕或者millis时间到，当前线程一般情况下进入RUNNABLE状态，也有可能进入BLOCKED状态（因为join是基于wait实现的）。
 - obj.wait()，当前线程调用对象的wait()方法，当前线程释放对象锁，进入等待队列。依靠 - notify()/notifyAll()唤醒或者wait(long timeout) timeout时间到自动唤醒。
 - obj.notify()唤醒在此对象监视器上等待的单个线程，选择是任意性的。notifyAll()唤醒在此对象监视器上等待的所有线程。
 - LockSupport.park()/LockSupport.parkNanos(long nanos),LockSupport.parkUntil(long deadlines), 当前线程进入WAITING/TIMED_WAITING状态。对比wait方法,不需要获得锁就可以让线程进入WAITING/TIMED_WAITING状态，需要通过LockSupport.unpark(Thread thread)唤醒。

## 三、Java 高级部分

### 3.1 JVM 内存模型

![](https://img-blog.csdnimg.cn/20190216103626126.png?x-oss-process=image/watermark,type_ZmFuZ3poZW5naGVpdGk,shadow_10,text_aHR0cHM6Ly9ibG9nLmNzZG4ubmV0L20wXzM3NTI0NjYx,size_16,color_FFFFFF,t_70)


 - 程序计数器：线程私有；记录指令执行的位置；这里不会出现OutOfMemoryError
 - 虚拟机栈：线程私有；生命周期和线程一致；存储局部变量表、操作数栈、动态链接、方法出口等信息。(局部变量表：存放了编译期可知的各种基本类型(boolean、byte、char、short、int、float、long、double)、对象引用(reference 类型)和 returnAddress 类型(指向了一条字节码指令的地址)；会出现的异常：1、StackOverflowError：线程请求的栈深度大于虚拟机所允许的深度；2、OutOfMemoryError：如果虚拟机栈可以动态扩展，而扩展时无法申请到足够的内存。)
- 本地方法栈：线程私有；为虚拟机使用到的 Native 方法服务。也会有 StackOverflowError 和 OutOfMemoryError 异常。
 - 堆：线程共享；JVM 所管理的内存中最大的一块区域，主要是存放对象实例和数组；会有OutOfMemoryError：如果堆中没有内存完成实例分配，并且堆也无法再扩展时，抛出该异常。
 - 方法区：线程共享；存储已被虚拟机加载的类信息、常量、静态变量、即时编译器编译后的代码等数据。

### 3.2 JVM 类加载机制

#### 3.2.1 什么是类的加载

类的加载指的是将类的.class文件中的二进制数据读入到内存中，将其放在运行时数据区的***\*方法区\****内，然后在***\*堆区\****创建一个java.lang.Class对象，用来封装类在方法区内的数据结构。

![](https://images2015.cnblogs.com/blog/331425/201606/331425-20160621125943209-1443333281.png)

**加载**：查找并加载类的二进制数据。 主要做了一下三件事情：

（1）通过一个类的全限定名来获取其定义的二进制字节流

（2）将这个字节流所代表的的静态存储结构转化为方法区的运行时数据结构

（3）在堆中生成一个代表这个类的Class对象，作为方法区中这些数据的访问入口。

**连接**：

- 验证：确保被加载的类的正确性

>（1）文件格式的验证：验证.class文件字节流是否符合class文件的格式的规范，并且能够被当前版本的虚拟机处理。这里面主要对魔数、主版本号、常量池等等的校验（魔数、主版本号都是.class文件里面包含的数据信息、在这里可以不用理解）。

> （2）元数据验证：主要是对字节码描述的信息进行语义分析，以保证其描述的信息符合java语言规范的要求，比如说验证这个类是不是有父类，类中的字段方法是不是和父类冲突等等。

> （3）字节码验证：这是整个验证过程最复杂的阶段，主要是通过数据流和控制流分析，确定程序语义是合法的、符合逻辑的。在元数据验证阶段对数据类型做出验证后，这个阶段主要对类的方法做出分析，保证类的方法在运行时不会做出威胁虚拟机安全的事。

> （4）符号引用验证：它是验证的最后一个阶段，发生在虚拟机将符号引用转化为直接引用的时候。主要是对类自身以外的信息进行校验。目的是确保解析动作能够完成。

- 准备：为类的**静态变量**分配内存，并将其初始化为默认值

>（1）类变量（static）会分配内存，但是实例变量不会，实例变量主要随着对象的实例化一块分配到java堆中，

> （2）这里的初始值指的是数据类型默认值，而不是代码中被显示赋予的值。

- 解析：**虚拟机将常量池中的符号引用转化为直接引用的过程**

>符号引用：以一组符号来描述所引用的目标，可以是任何形式的字面量，只要是能无歧义的定位到目标就好，就好比在班级中，老师可以用张三来代表你，也可以用你的学号来代表你，但无论任何方式这些都只是一个代号（符号），这个代号指向你（符号引用）直接引用：直接引用是可以指向目标的指针、相对偏移量或者是一个能直接或间接定位到目标的句柄。和虚拟机实现的内存有关，不同的虚拟机直接引用一般不同。

**初始化**： 为**类的静态变量赋予正确的初始值**，JVM负责对类进行初始化，主要对类变量进行初始化。在Java中对类变量进行初始值设定有两种方式：

 ①声明类变量是指定初始值

 ②使用静态代码块为类变量指定初始值

**类初始化条条件：**

 - 创建类的实例。
 - 类的静态变量，或者为静态变量赋值。（被final修饰、已在编译期把结果放入常量池的静态字段除外）
 - 类的静态方法。
 - 使用反射来强制创建某个类或接口对应的java.lang.Class对象。
 - 初始化某个类的子类。
 - 直接使用java.exe命令来运行某个主类。
 - 如果初始化一个类的时候，如果发现父类还没有初始化，则需要先触发其父类的初始化。

**注意：**

1、通过子类类名调用父类静态代码，不会触发子类的初始化。
2、通过数组来创建对象不会触发此类的初始化。
3、通过调用静态常量不会触发初始化。

**类回收机制**

 - 1.该类所有的实例都已经被回收，也就是Java堆中不存在该类的任何实例。
 - 2.加载该类的ClassLoader已经被回收。
 - 3.该类对应的java.lang.Class对象没有在任何地方被引用，无法再任何地方通过反射访问该类的方法。

虚拟机可以对满足上述3个无用类进行回收，这个说的仅仅是“可以”，而不是和对象一样，不使用了就必然回收。

**类加载器：**

![](https://images2015.cnblogs.com/blog/331425/201606/331425-20160621125944459-1013316302.jpg)

1）**启动类加载器**（Bootstrap Class-Loader），加载 `jre/lib` 包下面的 jar 文件，比如说常见的 rt.jar。

2）**扩展类加载器**（Extension or Ext Class-Loader），加载 `jre/lib/ext` 包下面的 jar 文件。

3）**应用类加载器**（Application or App Clas-Loader），根据程序的类路径（classpath）来加载 Java 类。

**2）双亲委派模型的工作流程**

如果一个类加载器收到了类加载的请求，它首先不会自己去尝试加载这个类，而是把请求委托给父加载器去完成，依次向上，因此，所有的类加载请求最终都应该被传递到顶层的启动类加载器中，只有当父加载器在它的搜索范围中没有找到所需的类时，即无法完成该加载，子加载器才会尝试自己去加载该类。

```java
public abstract class ClassLoader {
    private final ClassLoader parent;

    public Class<?> loadClass(String name) throws ClassNotFoundException {
        return loadClass(name, false);
    }

    protected Class<?> loadClass(String name, boolean resolve) throws ClassNotFoundException {
        synchronized (getClassLoadingLock(name)) {
            Class<?> c = findLoadedClass(name);
            if (c == null) {
                try {
                    if (parent != null) {
                        c = parent.loadClass(name, false);
                    } else {
                        c = findBootstrapClassOrNull(name);
                    }
                } catch (ClassNotFoundException e) {
                }

                if (c == null) {
                    c = findClass(name);
                }
            }
            if (resolve) {
                resolveClass(c);
            }
            return c;
        }
    }

    protected Class<?> findClass(String name) throws ClassNotFoundException {
        throw new ClassNotFoundException(name);
    }
}
```

**3）双亲委派模型优点（为什么用）**

采用双亲委派模式的是好处是Java类随着它的类加载器一起具备了一种带有优先级的层次关系，通过这种层级关可以**避免类的重复加载**，当父亲已经加载了该类时，就没有必要子ClassLoader再加载一次。其次是考虑到**安全因素**，java核心api中定义类型不会被随意替换，

**4）怎么实现类加载器**

一般来说，自己开发的类加载器只需要覆写findClass(String name)方法即可。java.lang.ClassLoader类的方法loadClass()封装了双亲委派模型的实现。该方法会首先调用findLoadedClass()方法来检查该类是否已经被加载过；如果没有加载过的话，会调用父类加载器的 loadClass()方法来尝试加载该类；如果父类加载器无法加载该类的话，就调用findClass()方法来查找该类。因此，为了保证类加载器都正确实现代理模式，在开发自己的类加载器时，最好不要覆写 loadClass()方法，而是覆写findClass()方法。

```java
public class FileClassLoader extends ClassLoader {
    @Override
    protected Class<?> findClass(String name) throws ClassNotFoundException {
        // 获取类的class文件字节数组
        byte[] classData = getClassData(name);
        if (classData == null) {
            throw new ClassNotFoundException();
        } else {
            //直接生成class对象
            return defineClass(name, classData, 0, classData.length);
        }
    }

    private byte[] getClassData(String className) {
        // 读取类文件的字节
        String path = classNameToPath(className);
        try {
            InputStream ins = new FileInputStream(path);
            ByteArrayOutputStream baos = new ByteArrayOutputStream();
            int bufferSize = 4096;
            byte[] buffer = new byte[bufferSize];
            int bytesNumRead = 0;
            // 读取类文件的字节码
            while ((bytesNumRead = ins.read(buffer)) != -1) {
                baos.write(buffer, 0, bytesNumRead);
            }
            return baos.toByteArray();
        } catch (IOException e) {
            e.printStackTrace();
        }
        return null;
    }
}
```

### 3.3 垃圾回收机制

####  3.3.1 垃圾判断算法

 - 引用计数法
    给每个对象添加一个计数器，当有地方引用该对象时计数器加1，当引用失效时计数器减1。用对象计数器是否为0来判断对象是否可被回收。缺点：**无法解决循环引用的问题**。

 - 可达性分析算法

   通过`GC ROOT`的对象作为搜索起始点，通过引用向下搜索，所走过的路径称为引用链。通过对象是否有到达引用链的路径来判断对象是否可被回收。（可作为`GC ROOT`的对象：**虚拟机栈中引用的对象，方法区中类静态属性引用的对象，方法区中常量引用的对象，本地方法栈中`JNI`引用的对象**）
   
   **GC管理的主要区域是Java堆，一般情况下只针对堆进行垃圾回收。方法区、栈和本地方法区不被GC所管理,因而选择这些区域内的对象作为GC roots,被GC roots引用的对象不被GC回收。**
   
   - *虚拟机栈中栈桢中的局部变量（也叫局部变量表）中引用的对象*
   - *方法区中类的静态变量、常量引用的对象*
   - *本地方法栈中 JNI (Native方法)引用的对象* 

#### 3.3.2 垃圾回收算法

 - 标记-清除算法
    标记清除算法（Mark-Sweep）是最基础的一种垃圾回收算法，它分为2部分，先把内存区域中的这些对象进行标记，哪些属于可回收标记出来，然后把这些垃圾拎出来清理掉。就像上图一样，清理掉的垃圾就变成未使用的内存区域，等待被再次使用。但它存在一个很大的问题，那就是内存碎片。

 - 复制算法
	复制算法（Copying）是在标记清除算法基础上演化而来，解决标记清除算法的内存碎片问题。它将可用内存按容量划分为大小相等的两块，每次只使用其中的一块。当这一块的内存用完了，就将还存活着的对象复制到另外一块上面，然后再把已使用过的内存空间一次清理掉。
 - 标记-整理算法
	标记-整理算法标记过程仍然与标记-清除算法一样，但后续步骤不是直接对可回收对象进行清理，而是让所有存活的对象都向一端移动，再清理掉端边界以外的内存区域。
 - 分代收集算法
     - 在新生代中，每次垃圾收集时都发现有大批对象死去，只有少量存活，那就选用复制算法，只需要付出少量存活对象的复制成本就可以完成收集。
     - 在老年代中，因为对象存活率高、没有额外空间对它进行分配担保，就必须使用标记-清理算法或者标记-整理算法来进行回收。

### 3.4 内存分配与管理

#### 3.4.1 对象的创建

在jvm遇到new关键字后，首先会去检查这个指令的参数是否能在常量池中定位到一个类的符号引用，并且去检查这个符号引用代表的类是否已被加载，解析和初始化过，如果没有就必须先执行类加载的全过程。在类加载检查后，jvm将会为新生对象在java堆中分配内存，对象所需要的内存大小在类加载的过程中即可完全确定。

在堆中对内存的分配可以分为两种方式，如果堆中的内存时连续的规整的，那么所有使用的内存放在一边，没有使用的内存放在另一边，中间放着一个指针作为分界的指示器，当为对象分配内存的时候，只需将指针移动，划分出一块没有使用的内存即可，这种分配方式成为“**指针碰撞**”。另一种方式是堆中的内存并不规整，所有的空闲内存都存储在一块空闲列表中，当为对象分配内存时只需更新该列表即可，这种分配方式成为“**空闲列表**”。选择哪种分配方式由堆的内存是否规整来决定。

在这里还有一点需要注意的是对象的创建时一个非常频繁的操作，当程序处于高并发的状况下时就不能保证线程安全了，例如当为对象A分配内存，当指针还没有来得及修改时，对象B又同时使用了原来的指针来分配内存，当发生这种情况时，我们有两种解决方案：
1）对分配的内存进行同步处理来保证操作的原子性。
2）把内存分配的动作按照线程划分在不同的空间中，即每一个线程在JVM堆上预先分配一块内存，称为**本地线程分配缓冲**（Thread Local Allocation Buffer,TLAB），哪个线程需要分配内存就现在这个线程的TLAB上分配。只有TLAB用完并且要分配新的TLAB时才需要同步锁定。JVM是否使用TLAB可以通过-XX:+/-UserTLAB参数来设定。

#### 3.4.2 对象内存布局 

对象在内存中存储的布局可以分为三块区域：**对象头（Header），实例数据（Instance Data）和对齐填充（Padding）**。

>对象头包括两部分信息：
>一部分是用于存储对象自身的运行数据，如哈希码（HashCode）,GC分代年龄，锁状态标志，线程持有的锁，偏向线程ID，偏向时间戳等。
>另一部分是类型指针，即对象指向它的类元数据的指针，虚拟机通过这个指针来确定这个对象是哪一个类的实例。当对象是一个java数组的时候，那么对象头还必须有一块用于记录数组长度的数据，因此虚拟机可以通过普通java对象的元数据信息确定java对象的大小，但是从数组的元数据中无法确定数组的大小。

#### 3.4.3 对象的访问定位

对于对象的访问方式有使用句柄和直接指针两种。
1.使用句柄：

<img src="https://img-blog.csdn.net/20180123160728170?watermark/2/text/aHR0cDovL2Jsb2cuY3Nkbi5uZXQvcXFfMzcxNDIzNDY=/font/5a6L5L2T/fontsize/400/fill/I0JBQkFCMA==/dissolve/70/gravity/SouthEast" style="zoom:67%;" />

如果使用句柄，那么reference中存储的是对象句柄地址，java堆划分一部分内存作为句柄池，句柄中包括了对象实例数据与类型数据各自的具体地址信息。

2.直接指针

<img src="https://img-blog.csdn.net/20180123160932913?watermark/2/text/aHR0cDovL2Jsb2cuY3Nkbi5uZXQvcXFfMzcxNDIzNDY=/font/5a6L5L2T/fontsize/400/fill/I0JBQkFCMA==/dissolve/70/gravity/SouthEast" style="zoom:67%;" />

直接使用指针，reference存放的就是对象地址，在java堆中就必须考虑如何放置访问实例的类型数据的信息。

**使用这两种访问方式，各有优劣，使用句柄最大的好处就是当对象被移动的时候只需要改变句柄的地址，无需修改reference。直接指针访问方式速度快，节省了很多开销对于频繁需要访问的对象。**

参考： https://www.imooc.com/article/42030

### 3.5 编译器

#### 3.5.1 什么是字节码、机器码、本地代码？

 - 字节码是指平常所了解的 .class 文件，Java 代码通过 javac 命令编译成字节码
 - 机器码和本地代码都是指机器可以直接识别运行的代码，也就是机器指令
 - 字节码是不能直接运行的，需要经过 JVM 解释或编译成机器码才能运行

#### 3.5.2 什么是编译和解释？ 

 - 编译器：把源程序的每一条语句都编译成机器语言,并保存成二进制文件,这样运行时计算机可以直接以机器语言来运行此程序,速度很快;
 - 解释器：只在执行程序时,才一条一条的解释成机器语言给计算机来执行,所以运行速度是不如编译后的程序运行的快的；

Java 需要将字节码逐条翻译成对应的机器指令并且执行，这就是传统的 JVM 的解释器的功能，正是由于解释器逐条翻译并执行这个过程的效率低，引入了 JIT 即时编译技术。

![](https://upload-images.jianshu.io/upload_images/6753966-b3130d7739d13d86?imageMogr2/auto-orient/strip|imageView2/2/w/700/format/webp)


## 四、JDK源码

### 2.1 HashMap源码


![](https://img-blog.csdnimg.cn/20181105181728652.png?x-oss-process=image/watermark,type_ZmFuZ3poZW5naGVpdGk,shadow_10,text_aHR0cHM6Ly9ibG9nLmNzZG4ubmV0L3dvc2hpbWF4aWFvMQ==,size_16,color_FFFFFF,t_70)

**HashMap 源码**
```java
public class HashMap<K,V> extends AbstractMap<K,V>
    implements Map<K,V>, Cloneable, Serializable {
    // 初始大小桶大小
    static final int DEFAULT_INITIAL_CAPACITY = 1 << 4;
    // 填装因子
    static final float DEFAULT_LOAD_FACTOR = 0.75f;

    //红黑树阈值
    static final int TREEIFY_THRESHOLD = 8;

    static class Node<K,V> implements Map.Entry<K,V> {
        final int hash;
        final K key;
        V value;
        Node<K,V> next; //【重要】

        Node(int hash, K key, V value, Node<K,V> next) {
            this.hash = hash;
            this.key = key;
            this.value = value;
            this.next = next;
        }
    }

    transient Node<K,V>[] table;

    // 取对象的hashCode值高16位和低16位异或
    static final int hash(Object key) {
        int h;
        return (key == null) ? 0 : (h = key.hashCode()) ^ (h >>> 16);
    }
    // 返回大于输入参数且最近的2的整数次幂的数, 比如10，则返回16
    static final int tableSizeFor(int cap) {
        int n = cap - 1;
        n |= n >>> 1;
        n |= n >>> 2;
        n |= n >>> 4;
        n |= n >>> 8;
        n |= n >>> 16;
        return (n < 0) ? 1 : (n >= MAXIMUM_CAPACITY) ? MAXIMUM_CAPACITY : n + 1;
    }

    // 未初始化table，在首次添加元素的时候，会触发扩容
    public HashMap() {
        this.loadFactor = DEFAULT_LOAD_FACTOR; // 16
    }
    
    // 未初始化table，在首次添加元素的时候，会触发扩容
    public HashMap(int initialCapacity) {
        this(initialCapacity, DEFAULT_LOAD_FACTOR);
    }
    
    // 未初始化table，在首次添加元素的时候，会触发扩容
    public HashMap(int initialCapacity, float loadFactor) {
        this.loadFactor = loadFactor;
        this.threshold = tableSizeFor(initialCapacity);
    }

    Node<K,V> newNode(int hash, K key, V value, Node<K,V> next) {
        return new Node<>(hash, key, value, next);
    }

    // 【重点】put操作
    public V put(K key, V value) {
        return putVal(hash(key), key, value, false, true);
    }

    final V putVal(int hash, K key, V value, boolean onlyIfAbsent,
                   boolean evict) {
        Node<K,V>[] tab; Node<K,V> p; int n, i;
        // 初始化tab、n变量
        if ((tab = table) == null || (n = tab.length) == 0)
            n = (tab = resize()).length; // 扩容机制
        // 根据hash值从tab数组中查找元素
        if ((p = tab[i = (n - 1) & hash]) == null)
            // 不存在，则创建新Node节点
            tab[i] = newNode(hash, key, value, null);
        else {
            // 插入的节点已经存在，接下来就要根据key找到该节点
            Node<K,V> e; K k;
            if (p.hash == hash &&
                ((k = p.key) == key || (key != null && key.equals(k))))
                // hash相等并且 key相等 或者equals相同
                e = p;
            else if (p instanceof TreeNode)
                // 在红黑树中查找
                e = ((TreeNode<K,V>)p).putTreeVal(this, tab, hash, key, value);
            else {
                // 在链表中查找
                for (int binCount = 0; ; ++binCount) {
                    if ((e = p.next) == null) {
                        p.next = newNode(hash, key, value, null);
                        // 新添加链表之后，判断链表长度>= 8 会触发转红黑树
                        // treeifyBin 内部还会判断元素元素超过64才会转红黑树
                        if (binCount >= TREEIFY_THRESHOLD - 1)
                            treeifyBin(tab, hash);
                        break;
                    }
                    if (e.hash == hash &&
                        ((k = e.key) == key || (key != null && key.equals(k))))
                        break;
                    p = e;
                }
            }
            // 替换之前的节点值，返回之前的旧值
            if (e != null) {
                V oldValue = e.value;
                if (!onlyIfAbsent || oldValue == null)
                    e.value = value;
                afterNodeAccess(e);
                return oldValue;
            }
        }
        ++modCount;
        if (++size > threshold)
            // 扩容
            resize();
        return null;
    }

    // 【重点】get操作
    public V get(Object key) {
        Node<K,V> e;
        return (e = getNode(hash(key), key)) == null ? null : e.value;
    }

    final Node<K,V> getNode(int hash, Object key) {
        Node<K,V>[] tab; Node<K,V> first, e; int n; K k;
        // 初始化tab、n、first变量, 根据hash查找Node节点
        if ((tab = table) != null && (n = tab.length) > 0 &&
            (first = tab[(n - 1) & hash]) != null) {
            if (first.hash == hash &&
                ((k = first.key) == key || (key != null && key.equals(k))))
                // 如果hash相等并且key也相等
                return first;
            if ((e = first.next) != null) {
                if (first instanceof TreeNode)
                    // 在红黑树中查找
                    return ((TreeNode<K,V>)first).getTreeNode(hash, key);
                // 顺序遍历链表
                do {
                    if (e.hash == hash &&
                        ((k = e.key) == key || (key != null && key.equals(k))))
                        return e;
                } while ((e = e.next) != null);
            }
        }
        return null;
    }

    // 【重点】remove
    public V remove(Object key) {
        Node<K,V> e;
        return (e = removeNode(hash(key), key, null, false, true)) == null ?
            null : e.value;
    }

    final Node<K,V> removeNode(int hash, Object key, Object value,
                               boolean matchValue, boolean movable) {
        Node<K,V>[] tab; Node<K,V> p; int n, index;
        if ((tab = table) != null && (n = tab.length) > 0 &&
            (p = tab[index = (n - 1) & hash]) != null) {
            Node<K,V> node = null, e; K k; V v;
            if (p.hash == hash &&
                ((k = p.key) == key || (key != null && key.equals(k))))
                node = p;
            else if ((e = p.next) != null) {
                if (p instanceof TreeNode)
                    node = ((TreeNode<K,V>)p).getTreeNode(hash, key);
                else {
                    do {
                        if (e.hash == hash &&
                            ((k = e.key) == key ||
                             (key != null && key.equals(k)))) {
                            node = e;
                            break;
                        }
                        p = e;
                    } while ((e = e.next) != null);
                }
            }
            if (node != null && (!matchValue || (v = node.value) == value ||
                                 (value != null && value.equals(v)))) {
                if (node instanceof TreeNode)
                    ((TreeNode<K,V>)node).removeTreeNode(this, tab, movable);
                else if (node == p)
                    tab[index] = node.next;
                else
                    p.next = node.next;
                ++modCount;
                --size;
                afterNodeRemoval(node);
                return node;
            }
        }
        return null;
    }

    // 【重点JDK 1.8】tab扩容
    final Node<K,V>[] resize() {
        Node<K,V>[] oldTab = table; // 将当前table暂存到oldtab来操作
        int oldCap = (oldTab == null) ? 0 : oldTab.length;
        int oldThr = threshold;
        int newCap, newThr = 0;
        if (oldCap > 0) {
            if (oldCap >= MAXIMUM_CAPACITY) { // 旧table容量大于最大容量
                threshold = Integer.MAX_VALUE; // 设置装载因子为最大值
                return oldTab; // 不用扩容
            }
            else if ((newCap = oldCap << 1) < MAXIMUM_CAPACITY &&
                     oldCap >= DEFAULT_INITIAL_CAPACITY)
                // 新table长度扩大一倍，装载因子扩大一倍
                newThr = oldThr << 1; // double threshold
        }
        else if (oldThr > 0)
            newCap = oldThr;
        else {
            newCap = DEFAULT_INITIAL_CAPACITY;
            newThr = (int)(DEFAULT_LOAD_FACTOR * DEFAULT_INITIAL_CAPACITY);
        }
        if (newThr == 0) {
            float ft = (float)newCap * loadFactor;
            newThr = (newCap < MAXIMUM_CAPACITY && ft < (float)MAXIMUM_CAPACITY ?
                      (int)ft : Integer.MAX_VALUE);
        }
        threshold = newThr;
        Node<K,V>[] newTab = (Node<K,V>[])new Node[newCap];
        table = newTab;
        if (oldTab != null) {
            for (int j = 0; j < oldCap; ++j) {
                Node<K,V> e;
                if ((e = oldTab[j]) != null) {
                    oldTab[j] = null;
                    if (e.next == null)
                        // 重新hash过程
                        newTab[e.hash & (newCap - 1)] = e;
                    else if (e instanceof TreeNode)
                        ((TreeNode<K,V>)e).split(this, newTab, j, oldCap);
                    else { // preserve order
                        Node<K,V> loHead = null, loTail = null;
                        Node<K,V> hiHead = null, hiTail = null;
                        Node<K,V> next;
                        do {
                            next = e.next;
                            // 此时，旧数组上的数据就会根据(e.hash & oldCap) 是否等于0这个算法,被很巧妙地分为2类:
                            // ① 等于0时，则将该头节点放到新数组时的索引位置等于其在旧数组时的索引位置,记为低位区链表lo开头-low;
                            // ② 不等于0时,则将该头节点放到新数组时的索引位置等于其在旧数组时的索引位置再加上旧数组长度，记为高位区链表hi开头high.
                            if ((e.hash & oldCap) == 0) {
                                if (loTail == null)
                                    loHead = e;
                                else
                                    loTail.next = e;
                                loTail = e;
                            }
                            else {
                                if (hiTail == null)
                                    hiHead = e;
                                else
                                    hiTail.next = e;
                                hiTail = e;
                            }
                        } while ((e = next) != null);
                        if (loTail != null) {
                            loTail.next = null;
                            newTab[j] = loHead;
                        }
                        if (hiTail != null) {
                            hiTail.next = null;
                            newTab[j + oldCap] = hiHead;
                        }
                    }
                }
            }
        }
        return newTab;
    }
}
```

HashMap在扩容时，需要先创建一个新数组,然后再将旧数组中的数据转移到新数组上来oldCap
此时，旧数组上的数据就会根据(e.hash & oldCap) 是否等于0这个算法,被很巧妙地分为2类:
① 等于0时，则将该头节点放到新数组时的索引位置等于其在旧数组时的索引位置,记为低位区链表lo开头-low;
② 不等于0时,则将该头节点放到新数组时的索引位置等于其在旧数组时的索引位置再加上旧数组长度，记为高位区链表hi开头high.

6. 综上，可得出满足e.hash&oldCap不等于0的元素，其在新数组中的索引位置是其在旧数组中索引位置的基础上再加上旧数组长度个偏移量。

**【JDK1.7 扩容】**
```java
public V put(K key, V value) {
    //判断当前Hashmap(底层是Entry数组)是否存值（是否为空数组）
　　if (table == EMPTY_TABLE) {
　　　　inflateTable(threshold);//如果为空，则初始化
　　　　}
　　　　
　　　　//判断key是否为空
　　　　if (key == null)
　　　　　　return putForNullKey(value);//hashmap允许key为空
　　　　
　　　　//计算当前key的哈希值　　　　
　　　　int hash = hash(key);
　　　　//通过哈希值和当前数据长度，算出当前key值对应在数组中的存放位置
　　　　int i = indexFor(hash, table.length);
　　　　for (Entry<K,V> e = table[i]; e != null; e = e.next) {
　　　　　　Object k;
　　　　　　//如果计算的哈希位置有值（及hash冲突），且key值一样，则覆盖原值value，并返回原值value
　　　　　　if (e.hash == hash && ((k = e.key) == key || key.equals(k))) {
　　　　　　　　V oldValue = e.value;
　　　　　　　　e.value = value;
　　　　　　　　e.recordAccess(this);
　　　　　　　　return oldValue;
　　　　　　}
　　　　}
 
　　　　modCount++;
　　　　//存放值的具体方法
　　　　addEntry(hash, key, value, i);
　　　　return null;
}

    // 2倍扩容
    void resize(int newCapacity) {
    	//这里获取老table的长度，如果老table的长度已经是最大的容量了，那就没必要扩容了，直接返回。
        Entry[] oldTable = table;
        int oldCapacity = oldTable.length;
        if (oldCapacity == MAXIMUM_CAPACITY) {
            threshold = Integer.MAX_VALUE;
            return;
        }
        //如果可以扩容，则new一个新的数组
        Entry[] newTable = new Entry[newCapacity];
        //transfer方法将老数组的数据copy到新数组当中
        transfer(newTable, initHashSeedAsNeeded(newCapacity));
        //transfer完了， 就把新数组赋给全局变量table
        table = newTable;
        //再用新数组的容量计算新的阈值
        threshold = (int)Math.min(newCapacity * loadFactor, MAXIMUM_CAPACITY + 1);
    }

    // 头插法，容易形成环形结构
    void transfer(Entry[] newTable, boolean rehash) {
        int newCapacity = newTable.length;
        for (Entry<K,V> e : table) {
            while(null != e) {
                Entry<K,V> next = e.next;
                if (rehash) {
                    e.hash = null == e.key ? 0 : hash(e.key); //重新计算hash值
                }
                int i = indexFor(e.hash, newCapacity);
                e.next = newTable[i];
                newTable[i] = e;
                e = next;//继续下一个元素
            }
        }
    }

```
（1）为什么在JDK1.7的时候是先进行扩容后进行插入，而在JDK1.8的时候则是先插入后进行扩容的呢？
（2）为什么在JDK1.8中进行对HashMap优化的时候，把链表转化为红黑树的阈值是8,而不是7或者不是20呢（面试蘑菇街问过）？

参考： https://blog.csdn.net/woshimaxiao1/article/details/83661464


#### 2.2 ConcurrentHashMap

但是在 Java 8 之后， JDK 却弃用了这个策略，重新使用了 synchronized+cas。弃用原因，通过 JDK 的源码和官方文档看来， 他们认为的弃用分段锁的原因由以下几点：
1. 加入多个分段锁浪费内存空间。
2. 生产环境中， map 在放入时竞争同一个锁的概率非常小，分段锁反而会造成更新等操作的长时间等待。
3. 为了提高 GC 的效率

ConcurrentHashMap(JDK1.8)为什么要使用synchronized而不是如ReentranLock这样的可重入锁？
我想从下面几个角度讨论这个问题：
1. 锁的粒度
首先锁的粒度并没有变粗，甚至变得更细了。每当扩容一次，ConcurrentHashMap的并发度就扩大一倍。
2. Hash冲突
JDK1.7中，ConcurrentHashMap从过二次hash的方式（Segment -> HashEntry）能够快速的找到查找的元素。在1.8中通过链表加红黑树的形式弥补了put、get时的性能差距。
扩容
JDK1.8中，在ConcurrentHashmap进行扩容时，其他线程可以通过检测数组中的节点决定是否对这条链表（红黑树）进行扩容，减小了扩容的粒度，提高了扩容的效率。

链接：https://juejin.cn/post/7064061605185028110


#### 2.2 红黑树

红黑树是一种含有红黑结点并能自平衡的二叉查找树。它必须满足下面性质：

- 性质1：每个节点要么是黑色，要么是红色。
- 性质2：根节点是黑色。
- 性质3：每个叶子节点（NIL）是黑色。
- 性质4：每个红色结点的两个子结点一定都是黑色。
- **性质5：任意一结点到每个叶子结点的路径都包含数量相同的黑结点。**

从性质5又可以推出：

- 性质5.1：如果一个结点存在黑子结点，那么该结点肯定有两个子结点


### 2.3 ThreadLocal源码

ThreadLocal而是一个线程内部的存储类，可以在指定线程内存储数据，数据存储以后，只有指定线程可以得到存储数据。

**在JDK1.8中，Entry节点的K并不是线程，而是ThreadLocal对象实例，V是这个ThreadLocal对象实例的值。并且这个ThreadLocalMap并不是ThreadLocal在维护，而是Thread在维护，即每个线程都有一个ThreadLocalMap**。

```java
public class ThreadLocal<T> {
    private static final int HASH_INCREMENT = 0x61c88647;
    // static保证了每个线程所得到的hashCode都是不一样的。
    private static AtomicInteger nextHashCode = new AtomicInteger();
    private final int threadLocalHashCode = nextHashCode();
    private static int nextHashCode() {
        // 斐波那契散列法 
        return nextHashCode.getAndAdd(HASH_INCREMENT);
    }
    // 总之大量的实践证明：使用 0x61c88647 作为魔数生成的 threadLocalHashCode 再与2的幂取余，得到的结果分布很均匀。
    
    public T get() {
        Thread t = Thread.currentThread();
        // 获取当前线程的ThreadLocalMap
        ThreadLocalMap map = getMap(t);
        if (map != null) {
            ThreadLocalMap.Entry e = map.getEntry(this);
            if (e != null) {
                T result = (T)e.value;
                return result;
            }
        }
        return setInitialValue();
    }

    private T setInitialValue() {
        T value = initialValue();
        Thread t = Thread.currentThread();
        ThreadLocalMap map = getMap(t);
        if (map != null)
            map.set(this, value);
        else
            createMap(t, value);
        return value;
    }    
    
    void createMap(Thread t, T firstValue) {
        t.threadLocals = new ThreadLocalMap(this, firstValue);
    }    
    
    public void set(T value) {
        Thread t = Thread.currentThread();
        ThreadLocalMap map = getMap(t);
        if (map != null)
            map.set(this, value);
        else
            createMap(t, value);
    }
    
     public void remove() {
         ThreadLocalMap m = getMap(Thread.currentThread());
         if (m != null)
             m.remove(this);
     }

	// 从这里可以看出ThreadLocalMap对象是被Thread类持有的
    ThreadLocalMap getMap(Thread t) {
        return t.threadLocals;
    }

	// 内部类ThreadLocalMap
    static class ThreadLocalMap {
        static class Entry extends WeakReference<ThreadLocal<?>> {
            Object value;
			// 内部类Entity，实际存储数据的地方
			// Entry的key是ThreadLocal对象，不是当前线程ID或者名称
            Entry(ThreadLocal<?> k, Object v) {
                super(k);
                value = v;
            }
        }
        private int size = 0;
		// 注意这里维护的是Entry数组
        private Entry[] table;
        private static final int INITIAL_CAPACITY = 16;
        // 扩容阈值
        private void setThreshold(int len) {
            threshold = len * 2 / 3; 
        }
        
        private static int nextIndex(int i, int len) {
            return ((i + 1 < len) ? i + 1 : 0);
        }
        
        private static int prevIndex(int i, int len) {
            return ((i - 1 >= 0) ? i - 1 : len - 1);
        }        
        
        ThreadLocalMap(ThreadLocal<?> firstKey, Object firstValue) {
            table = new Entry[INITIAL_CAPACITY];
            int i = firstKey.threadLocalHashCode & (INITIAL_CAPACITY - 1);
            table[i] = new Entry(firstKey, firstValue);
            size = 1;
            setThreshold(INITIAL_CAPACITY); // 阈值10
        }        
        
        private void set(ThreadLocal<?> key, Object value) {
            Entry[] tab = table;
            int len = tab.length;
            // 基于斐波那契散列法获取当前 ThreadLocal 对象的散列值
            int i = key.threadLocalHashCode & (len-1);
			// 解决哈希冲突，线性探测法
            for (Entry e = tab[i];
                 e != null;
                 e = tab[i = nextIndex(i, len)]) {
                ThreadLocal<?> k = e.get(); // 弱引用的get()
				// 【1】已经存在，则直接覆盖
                if (k == key) {
                    e.value = value;
                    return;
                }
				// 【2】可以回收
                if (k == null) {
                    replaceStaleEntry(key, value, i);
                    return;
                }
            }
			// 【3】
            tab[i] = new Entry(key, value);
            int sz = ++size;
            if (!cleanSomeSlots(i, sz) && sz >= threshold)
                rehash();
        }               
        
        private void replaceStaleEntry(ThreadLocal<?> key, Object value,
                                       int staleSlot) {
            Entry[] tab = table;
            int len = tab.length;
            Entry e;
            int slotToExpunge = staleSlot;
            for (int i = prevIndex(staleSlot, len);
                 (e = tab[i]) != null;
                 i = prevIndex(i, len))
                if (e.get() == null)
                    slotToExpunge = i;
			
            for (int i = nextIndex(staleSlot, len);
                 (e = tab[i]) != null;
                 i = nextIndex(i, len)) {
                ThreadLocal<?> k = e.get();
                if (k == key) {
                    e.value = value;
                    tab[i] = tab[staleSlot];
                    tab[staleSlot] = e;
                    if (slotToExpunge == staleSlot)
                        slotToExpunge = i;
                    cleanSomeSlots(expungeStaleEntry(slotToExpunge), len);
                    return;
                }
                if (k == null && slotToExpunge == staleSlot)
                    slotToExpunge = i;
            }
            tab[staleSlot].value = null;
            tab[staleSlot] = new Entry(key, value);
            if (slotToExpunge != staleSlot)
                cleanSomeSlots(expungeStaleEntry(slotToExpunge), len);
        }       
        
        private boolean cleanSomeSlots(int i, int n) {
            boolean removed = false;
            Entry[] tab = table;
            int len = tab.length;
            do {
                i = nextIndex(i, len);
                Entry e = tab[i];
                if (e != null && e.get() == null) {
                    n = len;
                    removed = true;
                    i = expungeStaleEntry(i);
                }
            } while ( (n >>>= 1) != 0);
            return removed;
        }        
    }
}
```

**在循环过程中：**

- 如代码【1】，如果当前 ThreadLocal 对象正好等于 Entry 对象中的 key 属性，直接更新 ThreadLocal 中 value 的值；
- 如代码【2】，如果当前 ThreadLocal 对象不等于 Entry 对象中的 key 属性，并且 Entry 对象的 key 是空的，这里进行的逻辑其实是 **设置键值对，同时清理无效的 Entry** (一定程序防止内存泄漏，下文会有详细介绍)；
- 如代码【3】，如果在遍历中没有发现当前 TheadLocal 对象的散列值，也没有发现 Entry 对象的 key 为空的情况，而是满足了退出循环的条件，即 Entry 对象为空时，那么就会创建一个 **新的 Entry 对象进行存储** ，同时做一次 **启发式清理** ，将 Entry 数组中 key 为空，value 不为空的对象的 value 值释放；

**get 方法**

```java
private Entry getEntry(ThreadLocal<?> key) {
    int i = key.threadLocalHashCode & (table.length - 1);
    Entry e = table[i];
    if (e != null && e.get() == key)
        return e;
    else
        return getEntryAfterMiss(key, i, e);
}

private Entry getEntryAfterMiss(ThreadLocal<?> key, int i, Entry e) {
    Entry[] tab = table;
    int len = tab.length;

     while (e != null) {
        ThreadLocal<?> k = e.get();
        if (k == key) return e;
        if (k == null) expungeStaleEntry(i);
        else i = nextIndex(i, len);
        e = tab[i];
      }
      return null;
}

private int expungeStaleEntry(int staleSlot) {
    Entry[] tab = table;
    int len = tab.length;
	// 清理掉当前的脏数据
    tab[staleSlot].value = null;
    tab[staleSlot] = null;
    size--;
    Entry e;
    int i;
    // 继续往后清理
    for (i = nextIndex(staleSlot, len);(e = tab[i]) != null; i = nextIndex(i, len)) {
        ThreadLocal<?> k = e.get();
        if (k == null) {
             e.value = null;
             tab[i] = null;
             size--;
        } else {
             // 正常数据，查看是否hash冲突，如果冲突，寻找最接近h位置，放置当前的Entry
             int h = k.threadLocalHashCode & (len - 1);
             if (h != i) {
                  tab[i] = null;
                  while (tab[h] != null)
                      h = nextIndex(h, len);
                  tab[h] = e;
              }
        }
     }
     return i;
}
```

**扩容机制**： **ThreadLocalMap 的扩容机制** ，它在扩容前有两个判断的步骤，都满足后才会进行最终扩容：

- **ThreadLocalMap#set(ThreadLocal> key, Object value)** 方法中可能会触发启发式清理，在清理无效 Entry 对象后，如果数组长度大于等于数组定义长度的 2/3，则首先进行 rehash；

```java
    // rehash 会触发一次全量清理，如果数组长度大于等于数组定义长度的 3/4，则进行 resize(扩容)；
	private void rehash() {
            expungeStaleEntries();
            if (size >= threshold - threshold / 4)
                 resize();
    }
	// 进行扩容时，Entry 数组为扩容为 原来的2倍 ，重新计算 key 的散列值，
	//如果遇到 key 为 NULL 的情况，会将其 value 也置为 NULL，帮助虚拟机进行GC。
        private void resize() {
            Entry[] oldTab = table;
            int oldLen = oldTab.length;
            int newLen = oldLen * 2;
            Entry[] newTab = new Entry[newLen];
            int count = 0;

            for (int j = 0; j < oldLen; ++j) {
                Entry e = oldTab[j];
                if (e != null) {
                    ThreadLocal<?> k = e.get();
                    if (k == null) {
                        e.value = null; // Help the GC
                    } else {
                        int h = k.threadLocalHashCode & (newLen - 1);
                        while (newTab[h] != null)
                            h = nextIndex(h, newLen);
                        newTab[h] = e;
                        count++;
                    }
                }
            }
			// 重新设置下次扩容阈值
            setThreshold(newLen);
            size = count;
            table = newTab;
        }
```

**问题一：ThreadLocal和synchronized比较？**

- synchronized是同一时间最多只有一个线程执行，所以变量只需要存一份，算是一种时间换空间的思想

- ThreadLocal是多个线程互不影响，所以每个线程存一份变量，算是一种空间换时间的思想

**问题二： ThreadLocal会发生内存泄漏吗？**

ThreadLocal内存结构就会发现，Entry数组对象通过ThreadLocalMap最终被Thread持有，并且是强引用。也就是说Entry数组对象的生命周期和当前线程一样。即使ThreadLocal对象被回收了，Entry数组对象也不一定被回收，这样就有可能发生内存泄漏。ThreadLocal在设计的时候就提供了一些补救措施：

- Entry的key是弱引用的ThreadLocal对象，很容易被回收，导致key为null（但是value不为null）。所以在调用get()、set(T)、remove()等方法的时候，会自动清理key为null的Entity。
- remove()方法就是用来清理无用对象，防止内存泄漏的。所以每次用完ThreadLocal后需要手动remove()。

<img src="https://i0.hdslb.com/bfs/article/5da2fccd416f2f37612c7bceb92c494646fb8b36.jpg@1320w_714h.webp" style="zoom: 67%;" />

参考：https://blog.csdn.net/Baisitao_/article/details/100063561

参考：【threadlocal原理_一文让你彻底明白ThreadLocal】https://blog.csdn.net/weixin_39918682/article/details/111110660


### 2.4 线程池源码

<img src="https://img2018.cnblogs.com/blog/830738/201901/830738-20190114185355500-1378592607.png" style="zoom: 80%;" />

**1. 核心参数简介**

线程池的核心实现即 **ThreadPoolExecutor** 类。该类包含了几个核心属性，这些属性在可在构造方法进行初始化。在介绍核心属性前，我们先来看看 ThreadPoolExecutor 的构造方法，如下：

```js
public ThreadPoolExecutor(int corePoolSize,
                          int maximumPoolSize,
                          long keepAliveTime,
                          TimeUnit unit,
                          BlockingQueue<Runnable> workQueue,
                          ThreadFactory threadFactory,
                          RejectedExecutionHandler handler)
```

如上所示，构造方法的参数即核心参数，这里我用一个表格来简要说明一下各个参数的意义。如下：

| 参数            | 说明                                                         |
| :-------------- | :----------------------------------------------------------- |
| corePoolSize    | 核心线程数。当线程数小于该值时，线程池会优先创建新线程来执行新任务 |
| maximumPoolSize | 线程池所能维护的最大线程数                                   |
| keepAliveTime   | 空闲线程的存活时间                                           |
| workQueue       | 任务队列，用于缓存未执行的任务                               |
| threadFactory   | 线程工厂。可通过工厂为新建的线程设置更有意义的名字           |
| handler         | 拒绝策略。当线程池和任务队列均处于饱和状态时，使用拒绝策略处理新任务。默认是 AbortPolicy，即直接抛出异常 |

以上是各个参数的简介，下面我将会针对部分参数进行详细说明，继续往下看。

 **线程创建规则**

在 Java 线程池实现中，线程池所能创建的线程数量受限于 corePoolSize 和 maximumPoolSize 两个参数值。线程的创建时机则和 corePoolSize 以及 workQueue 两个参数有关。下面列举一下线程创建的4个规则（线程池中无空闲线程），如下：

1. **线程数量小于 corePoolSize，直接创建新线程处理新的任务**
2. **线程数量大于等于 corePoolSize，workQueue 未满，则缓存新任务**
3. **线程数量大于等于 corePoolSize，但小于 maximumPoolSize，且 workQueue 已满。则创建新线程处理新任务**
4. **线程数量大于等于 maximumPoolSize，且 workQueue 已满，则使用拒绝策略处理新任务**

简化一下上面的规则：

| 序号 | 条件                                                        | 动作             |
| :--- | :---------------------------------------------------------- | :--------------- |
| 1    | 线程数 < corePoolSize                                       | 创建新线程       |
| 2    | 线程数 ≥ corePoolSize，且 workQueue 未满                    | 缓存新任务       |
| 3    | corePoolSize ≤ 线程数 ＜ maximumPoolSize，且 workQueue 已满 | 创建新线程       |
| 4    | 线程数 ≥ maximumPoolSize，且 workQueue 已满                 | 使用拒绝策略处理 |

**资源回收**

考虑到系统资源是有限的，对于线程池超出 corePoolSize 数量的空闲线程应进行回收操作。进行此操作存在一个问题，即回收时机。目前的实现方式是当线程空闲时间超过 keepAliveTime 后，进行回收。除了核心线程数之外的线程可以进行回收，核心线程内的空闲线程也可以进行回收。回收的前提是`allowCoreThreadTimeOut`属性被设置为 true，通过`public void allowCoreThreadTimeOut(boolean)` 方法可以设置属性值。

**排队策略**

如3.1.2 线程创建规则一节中规则2所说，当线程数量大于等于 corePoolSize，workQueue 未满时，则缓存新任务。这里要考虑使用什么类型的容器缓存新任务，通过 JDK 文档介绍，我们可知道有3中类型的容器可供使用，分别是`同步队列`，`有界队列`和`无界队列`。对于有优先级的任务，这里还可以增加`优先级队列`。以上所介绍的4中类型的队列，对应的实现类如下：

| 实现类                | 类型       | 说明                                                         |
| :-------------------- | :--------- | :----------------------------------------------------------- |
| SynchronousQueue      | 同步队列   | 该队列不存储元素，每个插入操作必须等待另一个线程调用移除操作，否则插入操作会一直阻塞 |
| ArrayBlockingQueue    | 有界队列   | 基于数组的阻塞队列，按照 FIFO 原则对元素进行排序             |
| LinkedBlockingQueue   | 无界队列   | 基于链表的阻塞队列，按照 FIFO 原则对元素进行排序             |
| PriorityBlockingQueue | 优先级队列 | 具有优先级的阻塞队列                                         |

**拒绝策略**

如3.1.2 线程创建规则一节中规则4所说，线程数量大于等于 maximumPoolSize，且 workQueue 已满，则使用拒绝策略处理新任务。Java 线程池提供了4中拒绝策略实现类，如下：

| 实现类              | 说明                                          |
| :------------------ | :-------------------------------------------- |
| AbortPolicy         | 丢弃新任务，并抛出 RejectedExecutionException |
| DiscardPolicy       | 不做任何操作，直接丢弃新任务                  |
| DiscardOldestPolicy | 丢弃队列队首的元素，再次尝试加入队列          |
| CallerRunsPolicy    | 由调用线程执行新任务                          |

以上4个拒绝策略中，AbortPolicy 是线程池实现类所使用的策略。我们也可以通过方法`public void setRejectedExecutionHandler(RejectedExecutionHandler)`修改线程池决绝策略。

**重要操作**

**1. 线程的创建与复用**

在线程池的实现上，线程的创建是通过线程工厂接口`ThreadFactory`的实现类来完成的。默认情况下，线程池使用`Executors.defaultThreadFactory()`方法返回的线程工厂实现类。当然，我们也可以通过
 `public void setThreadFactory(ThreadFactory)`方法进行动态修改。具体细节这里就不多说了，并不复杂，大家可以自己去看下源码。
在线程池中，线程的复用是线程池的关键所在。这就要求线程在执行完一个任务后，不能立即退出。对应到具体实现上，工作线程在执行完一个任务后，会再次到任务队列获取新的任务。如果任务队列中没有任务，且 keepAliveTime 也未被设置，工作线程则会被一致阻塞下去。通过这种方式即可实现线程复用。

说完原理，再来看看线程的创建和复用的相关代码（基于 JDK 1.8），如下：

```java
private final AtomicInteger ctl = new AtomicInteger(ctlOf(RUNNING, 0));

public void execute(Runnable command) {
    if (command == null)
        throw new NullPointerException();

    int c = ctl.get();
    //1.当前池中线程比核心数少，新建一个线程执行任务
    if (workerCountOf(c) < corePoolSize) {   
        if (addWorker(command, true))
            return;
        c = ctl.get();
    }
    //2.核心池已满，但任务队列未满，添加到队列中
    if (isRunning(c) && workQueue.offer(command)) {   
        int recheck = ctl.get();
        if (!isRunning(recheck) && remove(command))    
        //如果这时被关闭了，拒绝任务
            reject(command);
        else if (workerCountOf(recheck) == 0)    
        //如果之前的线程已被销毁完，新建一个线程，避免有任务，但没线程运行
            addWorker(null, false);
    }
    //3.核心池已满，队列已满，试着创建一个新线程
    else if (!addWorker(command, false))
        reject(command);    
        //如果创建新线程失败了，说明线程池被关闭或者线程池完全满了，拒绝任务
}

private boolean addWorker(Runnable firstTask, boolean core) {
    retry:
    for (;;) {
        int c = ctl.get();
        int rs = runStateOf(c);
        // 检查queue empty
        if (rs >= SHUTDOWN &&
            ! (rs == SHUTDOWN &&
               firstTask == null &&
               ! workQueue.isEmpty()))
            return false;
        for (;;) {
            int wc = workerCountOf(c);
            if (wc >= CAPACITY ||
                wc >= (core ? corePoolSize : maximumPoolSize))
                return false;
            if (compareAndIncrementWorkerCount(c)) // CAS操作成功才会跳出循环
                break retry;
            c = ctl.get();  // Re-read ctl
            if (runStateOf(c) != rs)
                continue retry;
            // else CAS failed due to workerCount change; retry inner loop
        }
    }

    boolean workerStarted = false;
    boolean workerAdded = false;
    Worker w = null; // Worker就是implements Runnable
    try {
        w = new Worker(firstTask);
        final Thread t = w.thread;
        if (t != null) {
            final ReentrantLock mainLock = this.mainLock;
            mainLock.lock();
            try {
                // Recheck while holding lock.
                // Back out on ThreadFactory failure or if
                // shut down before lock acquired.
                int rs = runStateOf(ctl.get());

                if (rs < SHUTDOWN ||
                    (rs == SHUTDOWN && firstTask == null)) {
                    if (t.isAlive()) // precheck that t is startable
                        throw new IllegalThreadStateException();
                    workers.add(w); // 添加到HashSet集合workerAdded = true
                    int s = workers.size();
                    if (s > largestPoolSize)
                        largestPoolSize = s;
                    workerAdded = true;
                }
            } finally {
                mainLock.unlock();
            }
            if (workerAdded) {
                t.start(); // 开始执行新创建线程
                workerStarted = true;
            }
        }
    } finally {
        if (! workerStarted)
            addWorkerFailed(w); // ---> workers.remove(w);
    }
    return workerStarted;
}

// 真正线程执行的地方
final void runWorker(Worker w) {
    Thread wt = Thread.currentThread();
    Runnable task = w.firstTask;
    w.firstTask = null;
    w.unlock(); // allow interrupts
    boolean completedAbruptly = true;
    try {
        // 循环从阻塞队列里面取task，如果为null，则执行compareAndDecrementWorkerCount(c) 返回努力了， 线程自动结束运行消亡
        // getTask(): workQueue.poll(keepAliveTime, TimeUnit.NANOSECONDS)
        while (task != null || (task = getTask()) != null) {
            w.lock();
            if ((runStateAtLeast(ctl.get(), STOP) ||
                (Thread.interrupted() &&
                runStateAtLeast(ctl.get(), STOP))) &&
                !wt.isInterrupted())
                wt.interrupt();
            try {
                beforeExecute(wt, task); // 钩子函数 1
                Throwable thrown = null;
                try {
                    task.run(); // 真正执行
                } catch (RuntimeException x) {
                    thrown = x; throw x;
                } catch (Error x) {
                    thrown = x; throw x;
                } catch (Throwable x) {
                    thrown = x; throw new Error(x);
                } finally {
                    afterExecute(task, thrown); // // 钩子函数 2
                }
            } finally {
                task = null;
                w.completedTasks++;
                w.unlock();
            }
        }
        completedAbruptly = false;
    } finally {
        processWorkerExit(w, completedAbruptly);
    }
}
```

**提交任务：**

ExecutorService 提供了两种提交任务的方法：

- execute()：提交不需要返回值的任务
execute() 的参数是一个 Runnable，也没有返回值。因此提交后无法判断该任务是否被线程池执行成功。
- submit()：提交需要返回值的任务
- 方法execute()提交的未执行的任务可以通过remove(Runnable)方法删除，而submit()提交的任务即使还未执行也不能通过remove(Runnable)方法删除。
- execute中抛出异常。
① execute中的是Runnable接口的实现，所以只能使用try、catch来捕获Checked Exception，通过实现UncaughtExceptionHande接口处理UncheckedException， 即和普通线程的处理方式完全一致
②submit中抛出异常
不管提交的是Runnable还是Callable类型的任务，如果不对返回值Future调用get()方法，都会吃掉异常

```java
<T> Future<T> submit(Callable<T> task);
<T> Future<T> submit(Runnable task, T result);
Future<?> submit(Runnable task);
```

**关闭线程池**

我们可以通过`shutdown`和`shutdownNow`两个方法关闭线程池。两个方法的区别在于，shutdown 会将线程池的状态设置为`SHUTDOWN`，同时该方法还会中断空闲线程。shutdownNow 则会将线程池状态设置为`STOP`，并尝试中断所有的线程。中断线程使用的是`Thread.interrupt`方法，未响应中断方法的任务是无法被中断的。最后，shutdownNow 方法会将未执行的任务全部返回。

调用 shutdown 和 shutdownNow 方法关闭线程池后，就不能再向线程池提交新任务了。对于处于关闭状态的线程池，会使用拒绝策略处理新提交的任务。

**几种常见线程池：**

一般情况下，我们并不直接使用 ThreadPoolExecutor 类创建线程池，而是通过 Executors 工具类去构建线程池。通过 Executors 工具类，我们可以构造5中不同的线程池。下面通过一个表格简单介绍一下几种线程池，如下：

| 静态构造方法                             | 说明                                                         |
| :--------------------------------------- | :----------------------------------------------------------- |
| newFixedThreadPool(int nThreads)         | 构建包含固定线程数的线程池，默认情况下，空闲线程不会被回收   |
| newCachedThreadPool()                    | 构建线程数不定的线程池，线程数量随任务量变动，空闲线程存活时间超过60秒后会被回收 |
| newSingleThreadExecutor()                | 构建线程数为1的线程池，等价于 newFixedThreadPool(1) 所构造出的线程池 |
| newScheduledThreadPool(int corePoolSize) | 构建核心线程数为 corePoolSize，可执行定时任务的线程池        |
| newSingleThreadScheduledExecutor()       | 等价于 newScheduledThreadPool(1)                             |

**注意点：**

线程池里的线程从阻塞队列里拿任务，如果存在非核心线程，假设阻塞队列里没有任务，那么非核心线程也要在等到keepAliveTime时间后才会释放。如果当前仅有核心线程存在，如果允许释放核心线程的话，也就和非核线程的处理方式一样，反之，则通过take一直阻塞直到拿到任务，这也就是线程池里的核心线程为什么不死的原因。

线程池不区分核心线程和非核心线程，线程池是期望达到corePoolSize的并发状态，并允许在不得已情况下超载，达到corePoolSize ～ maximumPoolSize 的并发状态

参考： https://cloud.tencent.com/developer/article/1109643

### 2.5 AQS源码

![](https://images2015.cnblogs.com/blog/721070/201705/721070-20170504110246211-10684485.png)

**ReentrantLock 用法**

```java
ReentrantLock mLock = new ReentrantLock();
mLock.lock();
try {
	// 业务逻辑
} finaly {
	mLock.unlock();
}
```

**ReentrantLock 源码剖析**

```java
public class ReentrantLock implements Lock, java.io.Serializable {
    private final Sync sync;
	
    // 初始化默认为非公平锁
    public ReentrantLock() {
        sync = new NonfairSync();
    }

    public ReentrantLock(boolean fair) {
        sync = (fair ? new FairSync() : new NonfairSync());
    }

    public void lock() {
        sync.lock();
    }

    public void lockInterruptibly() throws InterruptedException {
        sync.acquireInterruptibly(1);
    }

    public boolean tryLock() {
        return sync.nonfairTryAcquire(1);
    }

    public void unlock() {
        sync.release(1);
    }
	
    public Condition newCondition() {
        return sync.newCondition();
    }
	
    abstract static class Sync extends AbstractQueuedSynchronizer {
        private static final long serialVersionUID = -5179523762034025860L;
        
        abstract void lock();
        
        final boolean nonfairTryAcquire(int acquires) {
            final Thread current = Thread.currentThread();
            int c = getState();
            // 如果锁的state为0, 则尝试CAS操作将state修改为1
            if (c == 0) {
                if (compareAndSetState(0, acquires)) {
                    // 设置state=1成功，将当前线程设置为OwnerThread
                    setExclusiveOwnerThread(current);
                    return true;
                }
            } else if (current == getExclusiveOwnerThread()) {
                // 可重入，将state的值加1
                int nextc = c + acquires;
                if (nextc < 0) throw new Error("Maximum lock count exceeded");
                setState(nextc);
                return true;
            }
            return false;
        }
        
        // 释放锁将state减1，并且将OwnnerThread置null
        protected final boolean tryRelease(int releases) {
            int c = getState() - releases;
            if (Thread.currentThread() != getExclusiveOwnerThread())
                throw new IllegalMonitorStateException();
            boolean free = false;
            if (c == 0) {
                free = true;
                setExclusiveOwnerThread(null);
            }
            setState(c);
            return free;
        }

        protected final boolean isHeldExclusively() {
            return getExclusiveOwnerThread() == Thread.currentThread();
        }

        final ConditionObject newCondition() {
            return new ConditionObject();
        }

        final Thread getOwner() {
            return getState() == 0 ? null : getExclusiveOwnerThread();
        }

        final int getHoldCount() {
            return isHeldExclusively() ? getState() : 0;
        }

        final boolean isLocked() {
            return getState() != 0;
        }
    }
    
    // 非公平锁
    static final class NonfairSync extends Sync {
        private static final long serialVersionUID = 7316153563782823691L;

        final void lock() {
            // 第一次尝试CAS获取锁
            if (compareAndSetState(0, 1))
                // 如果获取锁成功，则将Owner线程设置为当前线程
                setExclusiveOwnerThread(Thread.currentThread());
            else
                acquire(1);
        }

        protected final boolean tryAcquire(int acquires) {
            return nonfairTryAcquire(acquires);
        }
    }

    // 公平锁
    static final class FairSync extends Sync {
        private static final long serialVersionUID = -3000897897090466540L;

        final void lock() {
            acquire(1);
        }

        protected final boolean tryAcquire(int acquires) {
            final Thread current = Thread.currentThread();
            int c = getState();
            if (c == 0) {
                // 和非公平锁相比，这里多了一个判断：是否有线程在等待
                if (!hasQueuedPredecessors() &&
                    compareAndSetState(0, acquires)) {
                    setExclusiveOwnerThread(current);
                    return true;
                }
            }
            else if (current == getExclusiveOwnerThread()) {
                int nextc = c + acquires;
                if (nextc < 0)
                    throw new Error("Maximum lock count exceeded");
                setState(nextc);
                return true;
            }
            return false;
        }
    }	

    // AbstractQueuedSynchronizer.acquire(int arg)
    public final void acquire(int arg) {
        if (!tryAcquire(arg) &&
            acquireQueued(addWaiter(Node.EXCLUSIVE), arg))
            selfInterrupt();
    }
}
```
**非公平锁**在lock()的时候，首先会进行一次CAS枪锁操作成功就获取锁，否则再去判断state是否为0，为0的话再次枪锁，否则判断是否为重入锁，否进入阻塞队列。
**公平锁**在lock()的时候多了一步判断**阻塞队列中是否有线程在等待**，没有的话就去CAS获取锁，否则进入阻塞队列。

>相对来说，非公平锁会有更好的性能，因为它的吞吐量比较大。当然，非公平锁让获取锁的时间变得更加不确定，可能会导致在阻塞队列中的线程长期处于饥饿状态。

总结：在获取同步状态时，同步器维护这一个同步队列，并持有对头节点和尾节点的引用。获取状态失败的线程会被包装成节点加入到尾节点后面称为新的尾节点，在进入同步队列后开始自旋，停止自旋的条件就是前驱节点为头节点并且成功获取到同步状态。在释放同步状态时，同步器调用tryRelease方法释放同步状态，然后唤醒头节点的后继节点。

**AbstractQueuedSynchronizer原理**

AbstractQueuedSynchronizer(抽象同步队列)简称AQS主要依赖一个int成员变量来表示**同步状态state**，以及一个**CLH等待队列**

```java
public abstract class AbstractQueuedSynchronizer extends AbstractOwnableSynchronizer implements java.io.Serializable {
    private static final sun.misc.Unsafe U = sun.misc.Unsafe.getUnsafe();
    static final class Node {
        static final Node SHARED = new Node(); // 共享
        static final Node EXCLUSIVE = null;    // 独占
        volatile Node prev;  // 前驱节点
        volatile Node next;  // 后继节点
        volatile Thread thread; // 当前节点对应的Thread线程
        Node nextWaiter;
    }
    
    // volatile 标识锁的状态(0 、 大于 0) 
    private volatile int state;
    private transient volatile Node head; // CLH头节点
    private transient volatile Node tail; // CLH尾节点
    
    protected final int getState() { 
        return state;
    }
    
    // 通常用于当前正持有锁的线程对state变量进行修改，不存在竞争，是线程安全的，所以此处没必要用CAS保证原子性，修改的性能更重要。
    protected final void setState(int newState) {
        state = newState;
    }
    // 通常用于在获取到锁之前，尝试加锁时，对state进行修改，这种场景下，由于当前线程不是锁持有者，
    // 所以对state的修改是线程不安全的，也就是说可能存在多个线程都尝试修改state,
    // 所以需要保证对state修改的原子性操作，即使用了unsafe类的本地CAS方法；
    protected final boolean compareAndSetState(int expect, int update) {
        return U.compareAndSwapInt(this, STATE, expect, update);
    }
    
    // 初始化CLH队列head
    private final void initializeSyncQueue() {
        Node h;
        if (U.compareAndSwapObject(this, HEAD, null, (h = new Node())))
            tail = h;
    }
    
    // 尝试CAS获取锁，如果没获取到则将当前线程添加到等待队列
    public final void acquire(int arg) {
        if (!tryAcquire(arg) && acquireQueued(addWaiter(Node.EXCLUSIVE), arg)) {
            selfInterrupt();
        }
    }
    
    // 添加Node到CLH队列
    private Node addWaiter(Node mode) {
        Node node = new Node(mode);
        for (;;) {
            Node oldTail = tail;
            if (oldTail != null) {
                // 设置node节点的前驱节点为队列尾节点
                U.putObject(node, Node.PREV, oldTail);
                // 设置CLH的的tail为node节点
                if (compareAndSetTail(oldTail, node)) {
                    // 设tail的后继为node节点
                    oldTail.next = node;
                    return node;
                }
            } else {
                initializeSyncQueue();
            }
        }
    }
    
    private Node enq(Node node) {
        for (;;) {
            Node oldTail = tail;
            if (oldTail != null) {
                U.putObject(node, Node.PREV, oldTail);
                if (compareAndSetTail(oldTail, node)) {
                    oldTail.next = node;
                    return oldTail;
                }
            } else {
                initializeSyncQueue();
            }
        }
    }
    
    // 自旋
    final boolean acquireQueued(final Node node, int arg) {
        try {
            boolean interrupted = false;
            for (;;) {
                // 获取node的前驱节点, 当前驱节点为head的时候，尝试CAS获取锁，成功则将自己设置为head节点
                final Node p = node.predecessor();
                if (p == head && tryAcquire(arg)) {
                    setHead(node);
                    p.next = null;
                    return interrupted;
                }
                // 获取不到锁，会在此处进入线程等待状态
                // 后续被唤醒的话，也是从这里出来，然后继续for循环
                if (shouldParkAfterFailedAcquire(p, node) &&
                    parkAndCheckInterrupt())
                    interrupted = true;
            }
        } catch (Throwable t) {
            cancelAcquire(node);
            throw t;
        }
    }
    
    // 在 acquire 失败后检查并更新node的status，如果需要阻塞线程就返回true
    private static boolean shouldParkAfterFailedAcquire(Node pred, Node node) {
        int ws = pred.waitStatus;
        // 前驱节点是正在等待状态
        if (ws == Node.SIGNAL) return true;
        if (ws > 0) {
            // 前驱取消了排队，那么当前节点就要遍历前面节点，找到最近一个正在等待的节点
            do {
                node.prev = pred = pred.prev;
            } while (pred.waitStatus > 0);
            pred.next = node;// 此处 pred.waitStatus < 0，亦即pred 还在等待尝试获取资源
        } else {
           // 前驱正在等待，则设置其状态为SIGNAL，让他获取资源后通知本节点，
            pred.compareAndSetWaitStatus(ws, Node.SIGNAL);
            // 但是本节点不能马上阻塞，因为设置不一定能成功,需要下次再次检查
        }
        return false;
    }

    private final boolean parkAndCheckInterrupt() {
        LockSupport.park(this);
        return Thread.interrupted();
    }
    
    // 判断CLH队列是否有等待的线程
    public final boolean hasQueuedPredecessors() {
        Node t = tail;
        Node h = head;
        Node s;
        return h != t &&
            ((s = h.next) == null || s.thread != Thread.currentThread());
    }
    
    // 释放锁，state减1，唤醒head的下一个节点或者从尾向前寻找一个等待状态正常的node节点并唤醒他
    public final boolean release(int arg) {
        if (tryRelease(arg)) {
            Node h = head;
            if (h != null && h.waitStatus != 0)
                unparkSuccessor(h);
            return true;
        }
        return false;
    }

    protected final boolean tryRelease(int releases) {
        int c = getState() - releases;
        if (Thread.currentThread() != getExclusiveOwnerThread())
            // 当前运行的线程和锁住的线程不是同一个，抛出监控状态异常错误
            throw new IllegalMonitorStateException();
        boolean free = false;
        if (c == 0) {
            // 如果为0，则意味着这时可以释放锁了
            free = true;
            setExclusiveOwnerThread(null);
            // 设置当前的占据锁的线程为null，给其他线程一个机会
        }
        setState(c);
        // 存在重入的机会，所以不一定就是释放该锁
        return free;
    }    

    private void unparkSuccessor(Node node) {
        int ws = node.waitStatus;
        if (ws < 0)// 可能需要释放通知信号，把状态置零，允许失败
            compareAndSetWaitStatus(node, ws, 0);

        Node s = node.next;// 找到后继节点
        if (s == null || s.waitStatus > 0) {  //如果后继节点为空或者已经取消
            s = null;  // 确保该节点的释放
            for (Node t = tail; t != null && t != node; t = t.prev)
            	// 【从队尾开始找到需要通知的最近的后继节点】
                if (t.waitStatus <= 0)
                    s = t;
        }
        if (s != null)
        	// 如果需唤醒的后继节点存在则唤醒之
            LockSupport.unpark(s.thread);
    } 
    
    /**
     * 以下为父类 AbstractOwnableSynchronizer 定义
     */
    private transient Thread exclusiveOwnerThread;
    protected final void setExclusiveOwnerThread(Thread thread) { exclusiveOwnerThread = thread; }
    protected final Thread getExclusiveOwnerThread() { return exclusiveOwnerThread; }
}
```
【解读】
lock() -> acquire(1) -> tryAcquire(arg) && acquireQueued(addWaiter(Node.EXCLUSIVE), arg)

**Condition条件队列**

```java
public Condition newCondition() {
    return sync.newCondition();
}

public class ConditionObject implements Condition, java.io.Serializable {
    private transient Node firstWaiter; // 头节点
    private transient Node lastWaiter;  // 尾节点

    public final void await() throws InterruptedException {
        if (Thread.interrupted())
            throw new InterruptedException();
        Node node = addConditionWaiter();
        int savedState = fullyRelease(node);
        int interruptMode = 0;
        while (!isOnSyncQueue(node)) {
            LockSupport.park(this); // 挂起调用await的线程
            if ((interruptMode = checkInterruptWhileWaiting(node)) != 0)
                break;
        }
        if (acquireQueued(node, savedState) && interruptMode != THROW_IE)
            interruptMode = REINTERRUPT;
        if (node.nextWaiter != null) // clean up if cancelled
            unlinkCancelledWaiters();
        if (interruptMode != 0)
            reportInterruptAfterWait(interruptMode);
    }
    
    private Node addConditionWaiter() {
        Node t = lastWaiter;
        // If lastWaiter is cancelled, clean out.
        if (t != null && t.waitStatus != Node.CONDITION) {
            unlinkCancelledWaiters();
            t = lastWaiter;
        }

        Node node = new Node(Node.CONDITION);

        if (t == null)
            firstWaiter = node;
        else
            t.nextWaiter = node;
        lastWaiter = node; // 添加到尾节点
        return node;
    }
    
    //只有获取锁的线程才能调用signal
    public final void signal() {
        if (!isHeldExclusively()) 
            throw new IllegalMonitorStateException();
        Node first = firstWaiter; // 尝试唤醒头节点
        if (first != null) doSignal(first);
    }
    
    /**
     ** 将first节点入AQS队列，并唤醒它
     **
     */
    private void doSignal(Node first) {
        do {
            if ( (firstWaiter = first.nextWaiter) == null)
                lastWaiter = null;
            first.nextWaiter = null;
        } while (!transferForSignal(first) &&
                (first = firstWaiter) != null);
    }    
    
    public final void signalAll() {
        if (!isHeldExclusively())
           throw new IllegalMonitorStateException();
        Node first = firstWaiter;
        if (first != null) doSignalAll(first);
    }
    
    // 唤醒所有等待节点
    private void doSignalAll(Node first) {
        lastWaiter = firstWaiter = null;
        do {
            Node next = first.nextWaiter;
            first.nextWaiter = null;
            transferForSignal(first);
            first = next;
        } while (first != null);
    }
}
```

**LinkedBlockingQueue 类**
```java
public class LinkedBlockingQueue<E> extends AbstractQueue<E>
        implements BlockingQueue<E>, java.io.Serializable {
	private final AtomicInteger count = new AtomicInteger();
    transient Node<E> head;
    private transient Node<E> last;
    private final ReentrantLock takeLock = new ReentrantLock();
    private final Condition notEmpty = takeLock.newCondition();
    private final ReentrantLock putLock = new ReentrantLock();
    private final Condition notFull = putLock.newCondition();	
	
	public LinkedBlockingQueue() {
        this(Integer.MAX_VALUE);
    }
	
	public LinkedBlockingQueue(int capacity) {
        if (capacity <= 0) throw new IllegalArgumentException();
        this.capacity = capacity;
        last = head = new Node<E>(null);
    }
	
    private static final long serialVersionUID = -6903933977591709194L;
	    static class Node<E> {
        E item;
        Node<E> next;
        Node(E x) { item = x; }
    }
	
	//【****重点****】
	public void put(E e) throws InterruptedException {
        if (e == null) throw new NullPointerException();

        int c = -1;
        Node<E> node = new Node<E>(e);
        final ReentrantLock putLock = this.putLock;
        final AtomicInteger count = this.count;
        putLock.lockInterruptibly();
        try {
            while (count.get() == capacity) {
                notFull.await();
            }
            enqueue(node);
            c = count.getAndIncrement();
            if (c + 1 < capacity)
                notFull.signal();
        } finally {
            putLock.unlock();
        }
        if (c == 0)
            signalNotEmpty();
    }
	
	private void enqueue(Node<E> node) {
        last = last.next = node;
    }
	
	//【****重点****】
    public E take() throws InterruptedException {
        E x;
        int c = -1;
        final AtomicInteger count = this.count;
        final ReentrantLock takeLock = this.takeLock;
        takeLock.lockInterruptibly();
        try {
            while (count.get() == 0) {
                notEmpty.await();
            }
            x = dequeue();
            c = count.getAndDecrement();
            if (c > 1)
                notEmpty.signal();
        } finally {
            takeLock.unlock();
        }
        if (c == capacity)
            signalNotFull();
        return x;
    }
	
    private E dequeue() {
        Node<E> h = head;
        Node<E> first = h.next;
        h.next = h; // help GC
        head = first;
        E x = first.item;
        first.item = null;
        return x;
    }	
}
```

**常见问题：**

上面的case只是各种线程执行方式的一种，实际场景中包含了各种各样的运行方式，每个线程执行的时间也长短不一，现在讨论几个常见的问题

（1）为什么在unparkSuccessor操作中从尾节点开始扫描

这个问题需要回头观察CLH队列是如何创建的，来到addWaiter方法
```
Node pred = tail;
if (pred != null) {
    node.prev = pred;
    if (compareAndSetTail(pred, node)) {
        // 通过CAS 操作后node节点为tail
        // 并且早就设置了node.prev = pred
        // 1、也就是前置的链表已经绑定完毕，后置的链表还未绑定
        pred.next = node;
        return node;
    }
}
```

在代码块1处执行完成之后，还未执行绑定后置链表操作，如果出现唤醒操作，从头部开始遍历存在一定几率使得无法获取到当前最新的节点（因为后置链表还未绑定，无法通过.next获取到下一个节点信息），而从尾部开始扫描则不会导致该问题
很巧妙的利用尾部扫描避免了可能的并发问题

（2）公平锁中的hasQueuedPredecessors操作，为什么要判断的头结点的下一个节点？第一个节点储存的数据是什么？
```
public final boolean hasQueuedPredecessors() {
    Node t = tail;
    Node h = head;
    Node s;
    return h != t &&
        ((s = h.next) == null || s.thread != Thread.currentThread());
}
```

在思考这个问题之前，需要时刻认为CLH队列一直都在动态的变化中，head和tail随时会发生变化。在构建CLH链表时，是先设置head，然后设置tail，那么如果有null的情况只有head != null && tail == null一旦在这个时刻添加尾节点成功，head.next 的值其实已经变化了，但是如果先获取head可能存在null的情况，所以先获取tail再获取head

（3）当前运行的线程在哪里
不存放在CLH队列中，样例图中也并未展示出来，其一直处于运行中，主要CLH队列的head节点线程为null

（4）节点的waitStatus和AQS的state的区别
两者表示的含义完全不一样，节点的waitStatus是表示节点状态，表达线程的状态，当其值大于0就认为该节点线程放弃竞争锁
AQS中的state表示该锁被占据的次数，某一时刻只能被一个线程一次或者多次占据，其他线程只能被挂起等待

参考： https://www.cnblogs.com/waterystone/p/4920797.html

参考： https://tech.meituan.com/2019/12/05/aqs-theory-and-apply.html

#### 2.5.1 CountDownLatch 

> 使一个线程等待其他线程各自执行完毕后再执行。是通过一个计数器来实现的，计数器的初始值是线程的数量。每当一个线程执行完毕后，计数器的值就-1，当计数器的值为0时，表示所有线程都执行完毕，然后在闭锁上等待的线程就可以恢复工作了。

```java
CountDownLatch latch = new CountDownLatch(2);
latch.countDown();
latch.await();
```

原理参考：【CountDownLatch的使用和原理解析】https://zhuanlan.zhihu.com/p/95835099

#### 2.5.2 CyclicBarrier: “可重复使用的栅栏”

>CyclicBarrier类可以实现一组线程相互等待，当所有线程都到达某个屏障点后再进行后续的操作

```java
public CyclicBarrier(int parties)  // parties 是参与线程的个数
public CyclicBarrier(int parties, Runnable barrierAction)   // Runnable 参数的是最后一个到达线程要做的任务
public int await() throws InterruptedException, BrokenBarrierException  //BrokenBarrierException 表示栅栏已经被破坏，破坏的原因可能是其中一个线程 await() 时被中断或者超时
```

原理参考：【CyclicBarrier原来是这样的】https://zhuanlan.zhihu.com/p/265530418

#### 2.5.3 Semaphore

>Semaphore 通常我们叫它信号量， 可以用来控制同时访问特定资源的线程数量，通过协调各个线程，以保证合理的使用资源。

```java
Semaphore semaphore=new Semaphore(2);   // state的值就代表当前所剩余的令牌数量
semaphore.acquire();    // 当前线程会尝试去同步队列获取一个令牌，获取令牌的过程也就是使用原子的操作去修改同步队列的state ,获取一个令牌则修改为state=state-1
semaphore.release();    // 线程会尝试释放一个令牌，释放令牌的过程也就是把同步队列的state修改为state=state+1的过程
```

原理参考：【Semaphore 使用及原理】

### 2.6 ArrayMap源码

#### 2.6.1 SparseArray 

SparseArray<E>是用于在Android平台上替代HashMap的数据结构,更具体的说，是用于替代key为int类型，value为Object类型的HashMap。

和ArrayMap类似，它的实现相比于HashMap更加节省空间，而且由于key指定为int类型，也可以节省int-Integer的装箱拆箱操作带来的性能消耗。

它也是**线程不安全的，允许value为null**。内部实现是基于两个数组。一个int[]数组mKeys，用于保存每个item的key，key本身就是int类型，所以可以理解hashCode值就是key的值.一个Object[]数组mValues，保存value。容量和key数组的一样。**扩容时只需要数组拷贝工作，不需要重建哈希表。**

```java
public class SparseArray<E> implements Cloneable {
    // 同来标记已删除的元素
    private static final Object DELETED = new Object();
    // GC标记
    private boolean mGarbage = false;
    // 用来保存key的数据
    private int[] mKeys;
    // 同来保存value的数组
    private Object[] mValues;
    // SparseArray的大小
    private int mSize;
    
    // 默认大小为10
    public SparseArray() {
        this(10);
    }
    
    public SparseArray(int initialCapacity) {
        if (initialCapacity == 0) {
            mKeys = EmptyArray.INT;
            mValues = EmptyArray.OBJECT;
        } else {
            mValues = ArrayUtils.newUnpaddedObjectArray(initialCapacity);
            mKeys = new int[mValues.length];
        }
        mSize = 0;
    }    
    
    // 深拷贝
    public SparseArray<E> clone() {
        SparseArray<E> clone = null;
        try {
            clone = (SparseArray<E>) super.clone();
            clone.mKeys = mKeys.clone();
            clone.mValues = mValues.clone();
        } catch (CloneNotSupportedException cnse) {}
        return clone;
    }
    
    // 【添加元素】
    public void put(int key, E value) {
        // 二分查找key对应的位置
        int i = ContainerHelpers.binarySearch(mKeys, mSize, key);
        if (i >= 0) {
            // 更新value值
            mValues[i] = value;
        } else {
            // 没找到，则取反返回应该插入的位置
            i = ~i;
            // 待插入的位置为已经删除的元素，则替换
            if (i < mSize && mValues[i] == DELETED) {
                mKeys[i] = key;
                mValues[i] = value;
                return;
            }
            // 如果size大小数组的长度，则进行GC回收完成之后再插入
            if (mGarbage && mSize >= mKeys.length) {
                gc();
                i = ~ContainerHelpers.binarySearch(mKeys, mSize, key);
            }
            // 这里涉及到扩容
            mKeys = GrowingArrayUtils.insert(mKeys, mSize, i, key);
            mValues = GrowingArrayUtils.insert(mValues, mSize, i, value);
            mSize++;
        }
    }
    
// ===================================================================================    
// [GrowingArrayUtils.java] 
    public static int[] insert(int[] array, int currentSize, int index, int element) {
        assert currentSize <= array.length;
        if (currentSize + 1 <= array.length) {
            // 这里涉及到移动元素的位置
            System.arraycopy(array, index, array, index + 1, currentSize - index);
            array[index] = element;
            return array;
        }
        int[] newArray = new int[growSize(currentSize)];
        System.arraycopy(array, 0, newArray, 0, index);
        newArray[index] = element;
        System.arraycopy(array, index, newArray, index + 1, array.length - index);
        return newArray;
    }   

    public static int growSize(int currentSize) {
        return currentSize <= 4 ? 8 : currentSize * 2;
    }
// ===============================================================================
    
    // 【查找元素】
    public E get(int key) {
        return get(key, null);
    }

    public E get(int key, E valueIfKeyNotFound) {
        // 二分查找返回key的位置
        int i = ContainerHelpers.binarySearch(mKeys, mSize, key);
        if (i < 0 || mValues[i] == DELETED) {
            return valueIfKeyNotFound;
        } else {
            return (E) mValues[i];
        }
    }
    
    // 【删除元素】
    public void delete(int key) {
        int i = ContainerHelpers.binarySearch(mKeys, mSize, key);
        if (i >= 0) {
            // 删除元素之后，将mGarbage标记为true
            if (mValues[i] != DELETED) {
                mValues[i] = DELETED;
                mGarbage = true;
            }
        }
    }
    
    // 【回收已经删除的元素】
    private void gc() {
        int n = mSize;
        int o = 0;
        int[] keys = mKeys;
        Object[] values = mValues;
        for (int i = 0; i < n; i++) {
            Object val = values[i];
            if (val != DELETED) {
                if (i != o) {
                    keys[o] = keys[i];
                    values[o] = val;
                    values[i] = null;
                }
                o++;
            }
        }

        mGarbage = false;
        mSize = o;
    }    
}
```

SparseArray是android里为<Interger,Object>这样的Hashmap而专门写的类,目的是提高内存效率，其核心是折半查找函数（binarySearch）。注意内存二字很重要，因为它仅仅提高内存效率，而不是提高执行效率，它只适用于android系统。SparseArray有两个优点：1.避免了自动装箱（auto-boxing），2.数据结构不会依赖于外部对象映射。我们知道HashMap 采用一种所谓的“Hash 算法”来决定每个元素的存储位置，存放的都是数组元素的引用，通过每个对象的hash值来映射对象。而SparseArray则是用数组数据结构来保存映射，然后通过折半查找来找到对象。但其实一般来说，SparseArray执行效率比HashMap要慢一点，因为查找需要折半查找，而添加删除则需要在数组中执行，而HashMap都是通过外部映射。但相对来说影响不大，最主要是SparseArray不需要开辟内存空间来额外存储外部映射，从而节省内存

总结来说，有几点设计思想还是值得学习的：
- 延迟删除机制
- 二分查找的返回值处理
- 利用gc函数一次性压缩空间，提高效率

#### 2.6.2 ArrayMap

ArrayMap 实现了implements Map<K, V>接口，所以它也是一个关联数组、哈希表。存储以key->value 结构形式的数据。它也是线程不安全的，允许key为null,value为null。

相比HashMap，空间效率更高。它的内部实现是基于两个数组。一个int[]数组，用于保存每个item的hashCode.一个Object[]数组，保存key/value键值对。容量是上一个数组的两倍。它可以避免在将数据插入Map中时额外的空间消耗（对比HashMap）。而且它扩容的更合适，扩容时只需要数组拷贝工作，不需要重建哈希表。

```java
public final class ArrayMap<K, V> implements Map<K, V> {
    //扩容默认的size， 4是相对效率较高的大小
    private static final int BASE_SIZE = 4;
    //表示集合是不可变的
    static final int[] EMPTY_IMMUTABLE_INTS = new int[0];
    //是否利用System.identityHashCode(key) 获取唯一HashCode模式。    
    final boolean mIdentityHashCode;

    int[] mHashes;
    Object[] mArray;
    int mSize;

    public ArrayMap() {
        this(0, false);
    }

    public ArrayMap(int capacity, boolean identityHashCode) {
        mIdentityHashCode = identityHashCode;
        // capacity < 0，构建一个不可变的ArrayMap
        if (capacity < 0) {
            mHashes = EMPTY_IMMUTABLE_INTS;
            mArray = EmptyArray.OBJECT;
        } else if (capacity == 0) {
            mHashes = EmptyArray.INT;
            mArray = EmptyArray.OBJECT;
        } else {
            allocArrays(capacity); // 【指定多少就是多少！】
        }
        mSize = 0;        
    }
    
    // 【查询元素】
    public V get(Object key) {
        final int index = indexOfKey(key);
        return index >= 0 ? (V)mArray[(index<<1)+1] : null;
    }
    
    public int indexOfKey(Object key) {
        return key == null ? indexOfNull()
                : indexOf(key, mIdentityHashCode ? System.identityHashCode(key) : key.hashCode());
    }    
    
    int indexOf(Object key, int hash) {
        final int N = mSize;
        if (N == 0) {
            return ~0;
        }

        int index = binarySearchHashes(mHashes, N, hash);
        // 没有找到该hash
        if (index < 0) {
            return index;
        }
        // 找到则判断key是否相同，如果不相同则hash冲突
        if (key.equals(mArray[index<<1])) {
            return index;
        }
        int end;
        // 查询index后面的key
        for (end = index + 1; end < N && mHashes[end] == hash; end++) {
            if (key.equals(mArray[end << 1])) return end;
        }
        // 查询index前面的key
        for (int i = index - 1; i >= 0 && mHashes[i] == hash; i--) {
            if (key.equals(mArray[i << 1])) return i;
        }
        // 真的没有找到
        return ~end;
    }
    
    // 【添加元素】
    public V put(K key, V value) {
        final int osize = mSize;
        final int hash;
        int index;
        // 处理key=null
        if (key == null) {
            hash = 0;
            index = indexOfNull();
        } else {
            hash = mIdentityHashCode ? System.identityHashCode(key) : key.hashCode();
            index = indexOf(key, hash);
        }
        // 处理覆盖操作
        if (index >= 0) {
            index = (index<<1) + 1;
            final V old = (V)mArray[index];
            mArray[index] = value;
            return old;
        }

        index = ~index;
        // 需要扩容
        if (osize >= mHashes.length) {
            // 如果容量大于8，则扩容一半。
            // 否则容量大于4，则扩容到8.
            // 否则扩容到4
            final int n = osize >= (BASE_SIZE*2) ? (osize+(osize>>1))
                    : (osize >= BASE_SIZE ? (BASE_SIZE*2) : BASE_SIZE);
            // 临时数组
            final int[] ohashes = mHashes;
            final Object[] oarray = mArray;
            // 分配空间完成扩容
            allocArrays(n);
            // 复制临时数组中的数组进新数组
            if (mHashes.length > 0) {
                System.arraycopy(ohashes, 0, mHashes, 0, ohashes.length);
                System.arraycopy(oarray, 0, mArray, 0, oarray.length);
            }
            freeArrays(ohashes, oarray, osize);
        }
        // 因为这时候已经找到了插入的index位置，所以mHashes与mArray都要挪一位，为了给即将插入的元素留下位置。
        if (index < osize) {
            System.arraycopy(mHashes, index, mHashes, index + 1, osize - index);
            System.arraycopy(mArray, index << 1, mArray, (index + 1) << 1, (mSize - index) << 1);
        }
        // 赋值操作
        mHashes[index] = hash;
        mArray[index<<1] = key;
        mArray[(index<<1)+1] = value;
        mSize++;
        return null;
    }
}
```



**ArrayMap 删除数组流程**

```java
public V remove(Object key) {
    final int index = indexOfKey(key);
    if (index >= 0) {
        return removeAt(index);
    }
    return null;
}

public V removeAt(int index) {
    final Object old = mArray[(index << 1) + 1];
    final int osize = mSize;
    final int nsize;
    if (osize <= 1) {
        // Now empty.
        final int[] ohashes = mHashes;
        final Object[] oarray = mArray;
        mHashes = EmptyArray.INT;   // 定义好的空缓存对象
        mArray = EmptyArray.OBJECT; // 定义好的空缓存对象
        freeArrays(ohashes, oarray, osize);
        nsize = 0;
    } else {
        nsize = osize - 1;
        // 当数组内存的大小大于8，且已存储数据的个数mSize小于数组空间大小的1/3的情况下，
        // 需要收紧数据的内容容量，分配新的数组，老的内存靠虚拟机自动回收。
        if (mHashes.length > (BASE_SIZE*2) && mSize < mHashes.length/3) {
            final int n = osize > (BASE_SIZE*2) ? (osize + (osize>>1)) : (BASE_SIZE*2);
            final int[] ohashes = mHashes;
            final Object[] oarray = mArray;
            allocArrays(n);
            if (CONCURRENT_MODIFICATION_EXCEPTIONS && osize != mSize) {
                throw new ConcurrentModificationException();
            }
            if (index > 0) {
                System.arraycopy(ohashes, 0, mHashes, 0, index);
                System.arraycopy(oarray, 0, mArray, 0, index << 1);
            }
            if (index < nsize) {
                System.arraycopy(ohashes, index + 1, mHashes, index, nsize - index);
                System.arraycopy(oarray, (index + 1) << 1, mArray, index << 1,
                        (nsize - index) << 1);
            } 
        } else {
            //当被移除的元素不是数组最末尾的元素时，则需要将后面的数组往前移动
            if (index < nsize) {
                System.arraycopy(mHashes, index + 1, mHashes, index, nsize - index);
                System.arraycopy(mArray, (index + 1) << 1, mArray, index << 1,
                        (nsize - index) << 1);
            }
            //再将最后一个位置设置为null
            mArray[nsize << 1] = null;
            mArray[(nsize << 1) + 1] = null;
        }
    }
    if (CONCURRENT_MODIFICATION_EXCEPTIONS && osize != mSize) {
        throw new ConcurrentModificationException();
    }
    mSize = nsize;
    return (V)old;
}
```

**ArrayMap 缓存策略**

```java
// 回收长度为4/8的hash、array数组,回收之后的数组保存为mTwiceBaseCache、mBaseCache
private static void freeArrays(final int[] hashes, final Object[] array, final int size) {
    if (hashes.length == (BASE_SIZE*2)) {
        synchronized (ArrayMap.class) {
            // CACHE_SIZE = 10
            if (mTwiceBaseCacheSize < CACHE_SIZE) {
                array[0] = mTwiceBaseCache;
                array[1] = hashes;
                // 前2为保存 array数组、hash数组。后面全部置空
                for (int i=(size<<1)-1; i>=2; i--) {
                    array[i] = null;
                }
                mTwiceBaseCache = array; 
                mTwiceBaseCacheSize++;
            }
        }
    } else if (hashes.length == BASE_SIZE) {
        synchronized (ArrayMap.class) {
            if (mBaseCacheSize < CACHE_SIZE) {
                array[0] = mBaseCache;
                array[1] = hashes;
                for (int i=(size<<1)-1; i>=2; i--) {
                    array[i] = null;
                }
                mBaseCache = array;
                mBaseCacheSize++;
            }
        }
    }
}

// 重新分配的时候mArray、mHashes直接用上次缓存的数组
private void allocArrays(final int size) {
    if (mHashes == EMPTY_IMMUTABLE_INTS) {
        throw new UnsupportedOperationException("ArrayMap is immutable");
    }
    // BASE_SIZE = 4
    if (size == (BASE_SIZE*2)) {
        synchronized (ArrayMap.class) {
            if (mTwiceBaseCache != null) {
                final Object[] array = mTwiceBaseCache;
                mArray = array;
                mTwiceBaseCache = (Object[])array[0];
                mHashes = (int[])array[1];
                array[0] = array[1] = null; // 把数组的前2为置空
                mTwiceBaseCacheSize--;
                return;
            }
        }
    } else if (size == BASE_SIZE) {
        synchronized (ArrayMap.class) {
            if (mBaseCache != null) {
                final Object[] array = mBaseCache;
                mArray = array;
                mBaseCache = (Object[])array[0];
                mHashes = (int[])array[1];
                array[0] = array[1] = null;
                mBaseCacheSize--;
                return;
            }
        }
    }
    // 如果分配的尺寸不为4或者8，就初始化
    mHashes = new int[size];
    mArray = new Object[size<<1];
}
```

- 数据结构
  - ArrayMap和SparseArray采用的都是两个数组，Android专门针对内存优化而设计的
  - HashMap采用：数组+链表+红黑树
- 内存优化
  - ArrayMap比HashMap更节省内存，综合性能方面在数据量不大的情况下，推荐使用ArrayMap；
  - Hash需要创建一个额外对象来保存每一个放入map的entry，且容量的利用率比ArrayMap低，整体更消耗内存
  - SparseArray比ArrayMap节省1/3的内存，但SparseArray只能用于key为int类型的Map，所以int类型的Map数据推荐使用SparseArray；
- 性能方面：
  - ArrayMap查找时间复杂度O(logN)；ArrayMap增加、删除操作需要移动成员，速度相比较慢，对于个数小于1000的情况下，性能基本没有明显差异
  - HashMap查找、修改的时间复杂度为O(1)；
  - SparseArray适合频繁删除和插入来回执行的场景，性能比较好
- 缓存机制
  - ArrayMap针对容量为4和8的对象进行缓存，可避免频繁创建对象而分配内存与GC操作，这两个缓存池大小的上限为10个，防止缓存池无限增大；
  - HashMap没有缓存机制
  - SparseArray有延迟回收机制，提供删除效率，同时减少数组成员来回拷贝的次数
- 扩容机制
  - ArrayMap是在容量满的时机触发容量扩大至原来的1.5倍，在容量不足1/3时触发内存收缩至原来的0.5倍，更节省的内存扩容机制
  - HashMap是在容量的0.75倍时触发容量扩大至原来的2倍，且没有内存收缩机制。HashMap扩容过程有hash重建，相对耗时。所以能大致知道数据量，可指定创建指定容量的对象，能减少性能浪费。
- 并发问题
  - ArrayMap是非线程安全的类，大量方法中通过对mSize判断是否发生并发，来决定抛出异常。但没有覆盖到所有并发场景，比如大小没有改变而成员内容改变的情况就没有覆盖
  - HashMap是在每次增加、删除、清空操作的过程将modCount加1，在关键方法内进入时记录当前mCount，执行完核心逻辑后，再检测mCount是否被其他线程修改，来决定抛出异常。这一点的处理比ArrayMap更有全面。

参考：【ArrayMap 笔记整理】https://blog.csdn.net/OneDeveloper/article/details/89817457

### 2.7  多线程算法题

 - 按序打印

我们提供了一个类：
```
public class Foo {
  public void first() { print("first"); }
  public void second() { print("second"); }
  public void third() { print("third"); }
}
```
三个不同的线程 A、B、C 将会共用一个 Foo 实例。一个将会调用 first() 方法， 一个将会调用 second() 方法， 还有一个将会调用 third() 方法。

请设计修改程序，以确保 second() 方法在 first() 方法之后被执行，third() 方法在 second() 方法之后被执行。

```
public class Foo {
//    private AtomicInteger atomicInteger1 = new AtomicInteger(0);
//    private AtomicInteger atomicInteger2 = new AtomicInteger(0);

//    private CountDownLatch countDownLatch1 = new CountDownLatch(1);
//    private CountDownLatch countDownLatch2 = new CountDownLatch(1);

    public Semaphore semaphore1 = new Semaphore(0);
    private Semaphore semaphore2 = new Semaphore(0);
    
    public Foo() {

    }

    public void first(Runnable printFirst) throws InterruptedException {
        // printFirst.run() outputs "first". Do not change or remove this line.
        printFirst.run();
        semaphore1.release();
//        atomicInteger1.getAndIncrement();
//        countDownLatch1.countDown();
    }

    public void second(Runnable printSecond) throws InterruptedException {
//        while (atomicInteger1.get() != 1) {
//
//        }
        // printSecond.run() outputs "second". Do not change or remove this line.
//        countDownLatch1.await();
        semaphore1.acquire();
        printSecond.run();
        semaphore2.release();
//        countDownLatch2.countDown();
//        atomicInteger2.getAndIncrement();
    }

    public void third(Runnable printThird) throws InterruptedException {
//        while (atomicInteger2.get() != 1) {
//
//        }
//        countDownLatch2.await();
        // printThird.run() outputs "third". Do not change or remove this line.
        semaphore2.acquire();
        printThird.run();
    }
}
```

 - 交替打印FooBar

```
class FooBar {
  public void foo() {
    for (int i = 0; i < n; i++) {
      print("foo");
    }
  }

  public void bar() {
    for (int i = 0; i < n; i++) {
      print("bar");
    }
  }
}
```
两个不同的线程将会共用一个 FooBar 实例。其中一个线程将会调用 foo() 方法，另一个线程将会调用 bar() 方法。请设计修改程序，以确保 "foobar" 被输出 n 次。

```
class FooBar {
    private int n;
    private Semaphore semaphore1 = new Semaphore(1);
    private Semaphore semaphore2 = new Semaphore(0);

    public FooBar(int n) {
        this.n = n;
    }

    public void foo(Runnable printFoo) throws InterruptedException {
        for (int i = 0; i < n; i++) {
            // printFoo.run() outputs "foo". Do not change or remove this line.
            semaphore1.acquire();
            printFoo.run();
            semaphore2.release();
        }
    }

    public void bar(Runnable printBar) throws InterruptedException {
        for (int i = 0; i < n; i++) {
            // printBar.run() outputs "bar". Do not change or remove this line.
            semaphore2.acquire();
            printBar.run();
            semaphore1.release();
        }
    }
}
```

- 打印零与奇偶数

```
class ZeroEvenOdd {
  public ZeroEvenOdd(int n) { ... }      // 构造函数
  public void zero(printNumber) { ... }  // 仅打印出 0
  public void even(printNumber) { ... }  // 仅打印出 偶数
  public void odd(printNumber) { ... }   // 仅打印出 奇数
}
相同的一个 ZeroEvenOdd 类实例将会传递给三个不同的线程：

线程 A 将调用 zero()，它只输出 0 。
线程 B 将调用 even()，它只输出偶数。
线程 C 将调用 odd()，它只输出奇数。
每个线程都有一个 printNumber 方法来输出一个整数。请修改给出的代码以输出整数序列 010203040506... ，其中序列的长度必须为 2n。
```

参考答案：
```
class ZeroEvenOdd {
    private int n;
    
    public ZeroEvenOdd(int n) {
        this.n = n;
    }

    Semaphore z = new Semaphore(1);
    Semaphore e = new Semaphore(0);
    Semaphore o = new Semaphore(0);
	
    public void zero(IntConsumer printNumber) throws InterruptedException {
        for(int i=0; i<n;i++) {
        	z.acquire();
        	printNumber.accept(0);
        	if((i&1)==0) {
        		o.release();
        	}else {
        		e.release();
        	}
        }
    }

    public void even(IntConsumer printNumber) throws InterruptedException {
        for(int i=2; i<=n; i+=2) {
        	e.acquire();
        	printNumber.accept(i);
        	z.release();
        }
    }

    public void odd(IntConsumer printNumber) throws InterruptedException {
        for(int i=1; i<=n; i+=2) {
        	o.acquire();
        	printNumber.accept(i);
        	z.release();
        }
    }
}
```

问题：现在有T1、T2、T3三个线程，你怎样保证T2在T1执行完后执行，T3在T2执行完后执行？

```java

public class JoinTestSync {
 
	public static void main(String[] args) throws InterruptedException {
		// TODO Auto-generated method stub
		ThreadJoinTest1 t1 = new ThreadJoinTest1("今天");
		ThreadJoinTest1 t2 = new ThreadJoinTest1("明天");
		ThreadJoinTest1 t3 = new ThreadJoinTest1("后天");
		/*
		 * 通过join方法来确保t1、t2、t3的执行顺序
		 * */
		t1.start();
		t1.join();	
		t2.start();
		t2.join();
		t3.start();
		t3.join();
	}
 
}
class ThreadJoinTest1 extends Thread{
    public ThreadJoinTest1(String name){
        super(name);
    }
    @Override
    public void run(){
        for(int i=0;i<5;i++){
            System.out.println(this.getName() + ":" + i);
        }
    }
}
```





## 五 Git


参考：【高频git面试题】 https://zhuanlan.zhihu.com/p/101954895


## Gradle 插件化

参考：【深度探索 Gradle 自动化构建技术（一、Gradle 核心配置篇）】https://juejin.cn/post/6844904122492125198

参考：【深度探索 Gradle 自动化构建技术（三、Gradle 核心解密）】https://juejin.cn/post/6844904132092903437

参考：【深度探索 Gradle 自动化构建技术（四、自定义 Gradle 插件）】https://juejin.cn/post/6844904135314128903
