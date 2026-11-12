---
title: Git 原理剖析
---

## 一、版本控制简介

版本控制系统，是一种记录一个或若干文件内容变化，以便将来查阅特定版本修订情况的系统。

（1）本地版本控制，每个文件拷贝一份修改记录，V1、V2、V3、。。。VN

<img src="https://git-scm.com/book/en/v2/images/local.png" style="zoom:50%;" />

（2）集中式版本控制，如何让在不同系统上的开发者协同工作？ 于是，集中化的版本控制系统（Centralized Version Control Systems，简称 CVCS）应运而生。 这类系统，诸如 CVS、Subversion 以及 Perforce 等，都有一个单一的集中管理的服务器，保存所有文件的修订版本，而协同工作的人们都通过客户端连到这台服务器，取出最新的文件或者提交更新。现在，每个人都可以在一定程度上看到项目中的其他人正在做些什么。 而管理员也可以轻松掌控每个开发者的权限，并且管理一个 CVCS 要远比在各个客户端上维护本地数据库来得轻松容易。最显而易见的缺点是中央服务器的单点故障。

<img src="https://images0.cnblogs.com/blog/168097/201308/06134209-f0d9dd8784944d7095d10459789d14f8.png" style="zoom:90%;" />

（3）分布式版本控制，客户端并不只提取最新版本的文件快照， 而是把代码仓库完整地镜像下来，包括完整的历史记录。 这么一来，任何一处协同工作用的服务器发生故障，事后都可以用任何一个镜像出来的本地仓库恢复。 因为每一次的克隆操作，实际上都是一次对代码仓库的完整备份

![](https://images0.cnblogs.com/blog/168097/201308/06134931-4af885cc5e6c43f69462871b6ede38cc.png)



**Git 就是一个分布式版本控制系统**，具有以下几个特点：
（1）直接记录快照，而非差异比较： 
（2）近乎所有操作都是本地执行： 在 Git 中的绝大多数操作都只需要访问本地文件和资源，一般不需要来自网络上其它计算机的信息。
（3）Git 保证完整性： Git 中所有的数据在存储前都计算校验和，然后以校验和来引用（SHA-1 散列，这是一个由 40 个十六进制字符（0-9 和 a-f）组成的字符串，基于 Git 中文件的内容或目录结构计算出来）。 这意味着不可能在 Git 不知情时更改任何文件内容或目录内容
（4）Git 一般只添加数据： 执行的 Git 操作，几乎只往 Git 数据库中 添加 数据。 你很难使用 Git 从数据库中删除数据，也就是说 Git 几乎不会执行任何可能导致文件不可恢复的操作。

**Git与SVN 区别点：**

1、Git 是分布式的，SVN 不是：这是 Git 和其它非分布式的版本控制系统，例如 SVN，CVS 等，最核心的区别。
2、Git 把内容按元数据方式存储，而 SVN 是按文件：所有的资源控制系统都是把文件的元信息隐藏在一个类似 .svn、.cvs 等的文件夹里。
3、Git 分支和 SVN 的分支不同：分支在 SVN 中一点都不特别，其实它就是版本库中的另外一个目录。
4、Git 没有一个全局的版本号，而 SVN 有：目前为止这是跟 SVN 相比 Git 缺少的最大的一个特征。
5、Git 的内容完整性要优于 SVN：Git 的内容存储使用的是 SHA-1 哈希算法。这能确保代码内容的完整性，确保在遇到磁盘故障和网络问题时降低对版本库的破坏。


## 二、Git基本概念

### 2.1 分区概念 

![Git分区概念](https://img-blog.csdnimg.cn/20210317070904631.png?x-oss-process=image/watermark,type_ZmFuZ3poZW5naGVpdGk,shadow_10,text_aHR0cHM6Ly9ibG9nLmNzZG4ubmV0L3FxXzQ2OTIxMDI4,size_16,color_FFFFFF,t_70)

**工作区 (workspace)**

就是我们当前工作空间，也就是我们当前能在本地文件夹下面看到的文件结构。初始化工作空间或者工作空间 clean 的时候，文件内容和 index 暂存区是一致的，随着修改，工作区文件在没有 add 到暂存区时候，工作区将和暂存区是不一致的。

**暂存区 (index)**

老版本概念也叫 Cache 区，就是文件暂时存放的地方，所有暂时存放在暂存区中的文件将随着一个 commit 一起提交到 local repository 此时 local repository 里面文件将完全被暂存区所取代。暂存区是 git 架构设计中非常重要和难理解的一部分。

**本地仓库 (local repository)**
git 是分布式版本控制系统，和其他版本控制系统不同的是他可以完全去中心化工作，你可以不用和中央服务器 (remote server) 进行通信，在本地即可进行全部离线操作，包括 log，history，commit，diff 等等。完成离线操作最核心是因为 git 有一个几乎和远程一样的本地仓库，所有本地离线操作都可以在本地完成，等需要的时候再和远程服务进行交互。

**远程仓库 (remote repository)**
中心化仓库，所有人共享，本地仓库会需要和远程仓库进行交互，也就能将其他所有人内容更新到本地仓库把自己内容上传分享给其他人。结构大体和本地仓库一样。


### 2.2 文件分类

Git将所有文件分成3类：已追踪的、被忽略的以及未追踪的。

1. 已追踪的（Tracked）
已追踪的文件是指已经在版本库，或者是在暂存区中的文件。

2. 被忽略的（Ignored）
被忽略的文件是指在工作目录中出现，但git并不记录该文件（夹）的变动。即 .gitignore 文件中声明的文件（夹）

3. 未追踪的（Untracked）
未追踪的文件是指那些不在前两类中的文件。在工作目录下新建的文件也是未追踪文件。


### 2.3 对象概念

Git 主要有四个对象，分别是 Blob，Tree， Commit， Tag 他们都用 SHA-1 进行命名。

**Blob 对象**

只用于存储单个文件内容，一般都是二进制的数据文件，不包含任何其他文件信息，比如不包含文件名和其他元数据。

**Tree 对象**

对应文件系统的目录结构，里面主要有：子目录 (tree)，文件列表 (blob)，文件类型以及一些数据文件权限模型等。

**Commit 对象**

是一次修改的集合，当前所有修改的文件的一个集合，可以类比一批操作的“事务”。是修改过的文件集的一个快照，随着一次 commit 操作，修改过的文件将会被提交到 local repository 中。通过 commit 对象，在版本化中可以检索出每次修改内容，是版本化的基石。


**Demo演示时间**


## 三、Git高级特性

### 3.1 撤销方法

- 撤销本地改动

```
git checkout -- 1.txt # 撤销再本地副本的1.txt文件改动
git reset --hard HEAD # 撤销在工作副本（working copy）中的所有本地改动
```

- 撤销已暂存的文件

```
git add 2.txt
git reset HEAD 2.txt
git commit -m 'add 2.txt'
```

- 撤销已提交的改动

```
git revert commitId # 这个操作实际上会自动产生一个新的提交。在提交中包括了你想要撤销的那个提交的所有反向改动
git reset --hard 2be18d9 # 加上--hard，Git将会丢弃所有你当前可能拥有的本地改动。整个项目将会被恢复成一个之前的旧版本。【重要】
```

### 3.2  合并方法

`git rebase 与 git merge区别`

**Merge 方式**：是一种`非破坏性的`操作，对现有分支不会以任何方式被更改，每次需要合并上游更改时，它都将产生一个额外的合并提交。如果master 提交非常活跃，这可能会严重污染你的 feature 分支历史记录。尽管可以使用高级选项 git log 缓解此问题，但它可能使其他开发人员难以理解项目的历史记录

（1）fast-forward（快进）合并

![fast-forward（快进）合并](https://backlog.com/git-tutorial/cn/img/post/stepup/capture_stepup1_4_1.png)

![1](https://backlog.com/git-tutorial/cn/img/post/stepup/capture_stepup1_4_2.png)

执行合并时，如果设定了non fast-forward选项，即使在能够fast-forward合并的情况下也会生成新的提交并合并。如下图：

![2](https://backlog.com/git-tutorial/cn/img/post/stepup/capture_stepup1_4_5.png)

（2）普通合并
![3](https://wac-cdn.atlassian.com/dam/jcr:e229fef6-2c2f-4a4f-b270-e1e1baa94055/02.svg?cdnVersion=457)

**Rebase 方式**

![](https://backlog.com/git-tutorial/cn/img/post/stepup/capture_stepup1_4_8.png)


![](https://backlog.com/git-tutorial/cn/img/post/stepup/capture_stepup1_4_9.png)


### 3.3  Git 子模块

>有种情况我们经常会遇到：某个工作中的项目需要包含并使用另一个项目。 也许是第三方库，或者你独立开发的，用于多个父项目的库。 现在问题来了：你想要把它们当做两个独立的项目，同时又想在一个项目中使用另一个。

Git 通过子模块来解决这个问题。 子模块允许你将一个 Git 仓库作为另一个 Git 仓库的子目录。 它能让你将另一个仓库克隆到自己的项目中，同时还保持提交的独立。

子模块的目录一般位于`.gitmodules`文件中
```
[submodule "common-sources/runtime/gfx"]
	path = common-sources/runtime/gfx
	url = https://git.woa.com/wechat-eb-team/gfx_in_runtime.git
[submodule "android/gapid/src/main/cc/xHook"]
	path = android/gapid/src/main/cc/xHook
	url = https://github.com/iqiyi/xHook.git
[submodule "common-sources/third_party/cpp-profiler"]
	path = common-sources/third_party/cpp-profiler
	url = https://git.woa.com/wechat-eb-team/cpp-profiler.git
[submodule "common-sources/third_party/js-binding"]
	path = common-sources/third_party/js-binding
	url = https://git.woa.com/wechat-android-dev/js-binding.git
```
1. 克隆含有子模块的项目
```
$ git submodule init
$ git submodule update
$ git clone --recurse-submodules
$ git submodule update --init --recursive
```
2. 子模块提交&更新
```

```


### 3.3 Git勾子

>和其它版本控制系统一样，Git 能在特定的重要动作发生时触发自定义脚本。 有两组这样的钩子：***\*客户端的\****和***\*服务器端的\****。 客户端钩子由诸如提交和合并这样的操作所调用，而服务器端钩子作用于诸如接收被推送的提交这样的联网操作。 你可以随心所欲地运用这些钩子。

钩子都被存储在 Git 目录下的 `hooks` 子目录中。 也即绝大部分项目中的 `.git/hooks`。这些示例的名字都是以 .sample 结尾，如果你想启用它们，得先移除这个后缀。

![](https://segmentfault.com/img/remote/1460000040370693)

| pre-commit | 钩子在键入提交信息前运行。 它用于检查即将提交的快照，例如，检查是否有所遗漏，确保测试运行，以及核查代码。 如果该钩子以非零值退出，Git 将放弃此次提交，不过你可以用 `git commit --no-verify` 来绕过这个环节。 你可以利用该钩子，来检查代码风格是否一致、尾随空白字符是否存在 |
|  ----  | ----  |
| commit-msg | 使用该钩子来核对提交信息是否遵循指定的模板 |
| post-commit | 钩子在整个提交过程完成后运行。 该钩子一般用于通知之类的事情。 |
|post-checkout|在 `git checkout` 成功运行后，`post-checkout` 钩子会被调用。你可以根据你的项目环境用它调整你的工作目录。 其中包括放入大的二进制文件、自动生成文档或进行其他类似这样的操作。|


### 3.4 Git Flow流程

![Git Flow](https://img-blog.csdnimg.cn/20210319231627579.png?x-oss-process=image/watermark,type_ZmFuZ3poZW5naGVpdGk,shadow_10,text_aHR0cHM6Ly9ibG9nLmNzZG4ubmV0L3FxXzQ2OTIxMDI4,size_16,color_FFFFFF,t_70)


## 四、Git 常用命令

1. git bisect & git blame

```
$ git blame -L 69,82 Makefile # Makefile中第69行到第82行分别来自哪个提交和提交者
$ git bisect start
$ git bisect bad
$ git bisect good v1.0
Bisecting: 6 revisions left to test after this
[ecb6e1bc347ccecc5f9350d878ce677feb13d3b2] error handling on repo
...
$ git bisect reset # 重置HEAD指针到最开始的位置
```

3. git pull 背后隐藏的操作

```
git pull = git fetch && git merge
git pull --rebase = git fetch && git rebase
```

git fetch : git fetch会首先检查本地仓库和远程仓库的差异，检查哪些不存在于本地仓库，然后将这些变动的提交拉取到本地。(但是，这里请注意，它是把远程提交拉取到本地仓库，而不是本地工作目录，它不会自行将这些新数据合并到当前工作目录中，我们需要继续执行git merge才会把这些变动合并到当前工作目录。)

4. git log 与 git reflog区别

>`git log`查看 commit 提交历史，获取内容已经进行倒序，可以使用 -n 参数来设置展示 commit 条数，使用参数 –pretty=oneline 来进行简化展示。(只能查看当前分支下的 commit 信息，查看其它分支 commit 需要切换分支)
>
>`git reflog` 查看本地的 commit 变更历史，并且 commit 是不区分在某个分支提交的，加上 -n 参数可限制返回记录数目

5. git switch 与 git checkout区别

>switch 命令用于创建分支、移动到其他分支以及切换到当前存储库的当前 HEAD 分支。

>checkout 命令用于切换最近活跃的分支；它还用于撤消对文件的更改，也可用于恢复文件。使用 checkout 分支的主要原因是切换到另一个分支并使其成为当前存储库中的新 head 分支。

例如：
```
git checkout -b new_branch
git switch -c new_branch
git checkout -- test.txt
git checkout -f
git checkout master --test.txt
```

6. git reset 三种模式

>git reset会修改HEAD到指定的状态，用法为: git reset 
>这条命令会使HEAD提向指定的Commit，一般会用到3个参数，这3个参数会影响到工作区与暂存区中的修改：
--soft: 只改变HEAD的State，不更改工作区与暂存区的内容
--mixed(默认): 撤销暂存区的修改，暂存区的修改会转移到工作区
--hard: 撤销工作区与暂存区的修改

其与git revert的区别：
>git revert 撤销某次操作，此次操作之前和之后的commit和history都会保留，并且把这次撤销
作为一次最新的提交
> git revert HEAD                  撤销前一次 commit
> git revert HEAD^               撤销前前一次 commit
> git revert commit （比如：fa042ce57ebbe5bb9c8db709f719cec2c58ee7ff）撤销指定的版本，撤销也会作为一次提交进行保存。

7. git diff 

>在不带任何参数的情况下，“git diff” 会为我们给所有在本地副本中还未被打包（unstaged）的变化做个比较，并显示出来。
>如果你仅仅是想要查看那些对于已被打包的改动的比较结果，你可以选择使用 “git diff --staged” 命令。
>比较分支与版本：git diff master..xxx 或者git diff git diff 0023cdd..fcd6199

8. git stash

>将本地没提交的内容(git commit的内容不会被缓存 但git add的内容会被缓存)进行缓存并从当前分支移除，缓存的数据结构为堆栈，先进后出

```
git stash/git stash save "xxx" # 将没有提交的内容缓存并移除[只针对git add文件，未被追踪的文件是不会被缓存的]
git stash list  # 返回缓存的列表
git stash pop   # 将堆栈中最新的内容pop出来应用到当前分支上，且会删除堆中的记录
```

## 五、拓展

## 1. Git Large File Storage简介

![](https://images.gitee.com/uploads/images/2022/0419/143214_bc84b95c_551147.gif)

Git LFS相当于Git的一种插件式增强工具，简单讲，它是在Git仓库使用这些文件的 指针代替 实际文件，而把实际文件存储在远程端LFS服务器，同时在本地仓库中实时追踪这些文件的变动。

`git lfs track "*.a"  // 追踪所有后缀为a的文件`
此命令执行后，会在项目根目录下创建一个名为”.gitattributes“的文件(需要加入版本控制)

```
cat .gitattributes
xx.a filter=lfs diff=lfs merge=lfs -text
git add .gitattributes
git add xx.a
git commit -m "Add xx.a"
```

**其他**

1. `git lfs ls-files` 可以显示当前被lfs追踪的文件列表
2. `git lfs track` 查看现有的文件追踪模式
3. `git lfs untrack "*xx.a"` 取消git fls对xx.a的追踪管理
4. `git lfs version` 查看当前所用git lfs版本
5. `git lfs pull` 如果起之前拉代码时，没有同时获取lfs对象，之后又需要将被lfs追踪的文件时，可执行此命令来拉取


## 2. Git Cheat Sheet

[Git Cheat Sheet ](https://education.github.com/git-cheat-sheet-education.pdf)

## 参考资料
[1. Git 官方介绍](https://git-scm.com/book/zh/v2/%E8%B5%B7%E6%AD%A5-%E5%85%B3%E4%BA%8E%E7%89%88%E6%9C%AC%E6%8E%A7%E5%88%B6)
[2. Git权威指南](https://raw.githubusercontent.com/xiao333ma/GitBookDownload/master/Git%E6%9D%83%E5%A8%81%E6%8C%87%E5%8D%97.pdf)
