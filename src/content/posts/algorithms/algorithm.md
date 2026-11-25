---
title: 数据结构与算法-复杂度分析
published: 2025-09-05
description: '数据结构与算法课程笔记：算法效率的分析方法'
image: ''
tags: []
category: '13-算法与数据结构'
order: 1
draft: false 
lang: ''
---

## 算法分析

对算法所需要的计算机资源（时间或空间）进行估算分析

## 时间复杂性(time complexity)

基本语句的执行次数*单次执行时间

以下面这一段代码为例

```cpp
int count = 0
for (int i=0,i<N,i++)
    if(a[i]==0)
        count++;
```

分析这段代码中存在的**操作**,**基本操作**指的是单个执行步骤，在此例中可以理解为程序中的关键计算步骤。例如，赋值、比较、数组访问等。这些操作应该用来估计程序的运行时间。

基本操作|次数|执行时间|
---|:---:|:---:|
  声明变量|2次|2 $t_1$ |
变量赋值|2次|2 $t_2$ |
比较操作<|N+1次| $(N+1)t_3$ |
比较操作==|N次| $Nt_4$ |
数组访问操作|N| $Nt_5$ |
++操作|N到2N次| $Nt_6\sim 2Nt_6$ |

再看一个例子：

```cpp
int count = 0;
for (int i=0; i<N; i++) {
    for (int j=i+1; j<N; j++) {
        if (a[i]+[j] == 0) {
            count++;
        }
    }
}
```

基本操作|次数|执行时间|
---|:---:|:---:|
声明变量|N+2|$(N+2)t_1$|
变量赋值|2N+2|$(2N+2)t_2$|
比较操作<| $\frac{N(N+1)}{2}+N+1$|$(\frac{N(N+1)}{2}+N+1)t_3$ |
比较操作==| $\frac{N(N-1)}{2}$|$\frac{N(N-1)}{2}t_4$ |
数组访问操作| $N(N-1)$|$N(N-1)t_5$ |
++操作| $\frac{N(N-1)}{2}$\sim N(N-1) | $\frac{N(N-1)}{2}t_6$ |

在进行时间复杂度分析时，我们关注的是**随着输入规模 $N$ 增长而增加的操作次数**，对于与 $N$ 无关的常数项，或者与$N$成线性相关的项，我们可以忽略。

因此保留下来的操作

基本操作|次数|执行时间|
---|:---:|:---:|
比较操作<|$\frac{N(N+1)}{2}$|$(\frac{N(N+1)}{2})t_3$|
比较操作==|$\frac{N(N-1)}{2}$|$\frac{N(N-1)}{2}t_4$|
数组访问操作|$N(N-1)$|$N(N-1)t_5$|
++操作|$\frac{N(N-1)}{2}\sim N(N-1)$ | $\frac{N(N-1)}{2}t_6$|

这些操作称为基本语句，基本语句的**执行次数**应该与**算法的时间代价**相当

### 时间代价函数

时间复杂性分析的目标是将算法的**时间代价**表示为一个函数 $f(N)$（有的也记作 $T(N)$），其中 $N$ 代表**输入规模**（输入规模不是数值的大小，而是存储输入需要的位数），用基本语句的**次数**（而非对应操作的具体时间）来衡量时间复杂性。

以上面这个代码为例，算一下 $f(N)$
$$
f(N) = (\frac{N(N+1)}{2})t_3 + \frac{N(N-1)}{2}t_4 + N(N-1)t_5 + (\frac{N(N-1)}{2}\sim N(N-1))t_6
$$

忽略基本语句对应操作的时间 $t_i$，用基本语句的**执行次数**来近似算法的时间代价
$$
f(N) = \frac{N(N+1)}{2} + \frac{N(N-1)}{2} + N(N-1) + (\frac{N(N-1)}{2}\sim N(N-1))\\[5pt]
= \frac{5}{2}N^2 - \frac{1}{2}N \sim 3N^2 - N
$$

进一步，忽略低阶项和常数项，得到$f(N)$的**渐近表示**，在这里引入**大O符号**（Big O Notation），表示至多同阶。
$$
f(N) = O(N^2)
$$

### 渐进表示符号

:::tip[渐进表示符号]

渐进表示符号其实是一个数学概念，形式化定义如下：

1. 大O符号（Big O Notation）对于给定的函数 $g(n)$ ,用 $\mathbf{O}(g(n))$ 表示函数 $f(n)$ 的集合，并且称 $g(n)$ 是 $f(n)$ 的一个**渐进上确界**
    $$
    f(n) = \mathbf{O}(g(n)) \iff \exists c > 0, n_0 > 0, \forall n \geq n_0, 0 \leq f(n) \leq c \cdot g(n)
    $$

2. 大 $\Omega$ 符号（Big Omega Notation）：对于给定的函数 $g(n)$,用 $\mathbf{O}(g(n))$ 表示函数 $f(n)$ 的集合，并且称 $g(n)$ 是 $f(n)$ 的一个**渐进下确界**
    $$
    f(n) = \Omega(g(n)) \iff \exists c > 0, n_0 > 0, \forall n \geq n_0, 0 \leq c \cdot g(n) \leq f(n)
    $$
3. 大 $\Theta$ 符号（Big Theta Notation）：对于给定的函数 $g(n)$,用 $\mathbf{\Theta}(g(n))$ 表示函数 $f(n)$ 的集合，并且称 $g(n)$ 是 $f(n)$ 的一个**渐进紧确界**

    $$
    f(n) = \Theta(g(n)) \iff \exists c_1 > 0, c_2 > 0, n_0 > 0, \forall n \geq n_0, 0 \leq c_1 \cdot g(n) \leq f(n) \leq c_2 \cdot g(n)
    $$
4. 小o符号表示 $f(n)$ 的增长率**严格小于** $g(n)$
    $$
    f(n) = o(g(n)) \iff \forall c > 0, \exists n_0 > 0, \forall n \geq n_0, 0 \leq f(n) < c \cdot g(n)
    $$
5. 小 $\omega$ 符号表示 $f(n)$ 的增长率**严格大于** $g(n)$

    $$
    f(n) = \omega(g(n)) \iff \forall c > 0, \exists n_0 > 0, \forall n \geq n_0, 0 \leq c \cdot g(n) < f(n)
    $$

+ 这里的等号不是严格的数学等号，而是类似 $\in$ 的一种符号
+ 这里面的常数 $c, c_1, c_2$ 和 $n_0$ 都是**正数**，函数 $f(n)$ 和 $g(n)$ 都是**非负**函数（严格来说叫渐进非负，就是当n足够大时满足非负）
+ 确定常数 $c, c_1, c_2$ 和 $n_0$ 的的过程依赖于具体的函数 $f(n)$ 和 $g(n)$
+ 小o符号和小 $\omega$ 符号，表示严格小于和严格大于，注意这两个定义中 $g(n)$ 的倍数因子 $c$ 满足**任意性**：

:::

在**算法分析**中，常用以下三种符号来表示**代价函数**在**输入规模达到一定程度**后渐近增长行为：

1. 大O符号（至多同阶），若m次多项式 $A(n)=a_mn^m+a_{m-1}n^{m-1}+\dotsb+a_1n+a_0$ ,则 $A(n)=\mathbf{O}(n^m)$

   + 忽略低阶项和常数项，关注输入规模 $N$ 增长
   + 可以把 $\mathbf{O}(N^n)$ 理解成阶数不超过n的函数族或多项式集合
   + $O(n^m)$ 描述代价函数的**最坏情况**，阶数越**低**代价函数增长的**上界**越**精确**

2. 大 $\Omega$ 符号（至少同阶），若m次多项式 $A(n)=a_mn^m+a_{m-1}n^{m-1}+\dotsb+a_1n+a_0$ ,则 $A(n)=\mathbf{\Omega}(n^m)$

   + $\Omega(n^m)$ 描述代价函数阶数的**最好情况**，阶数越**高**代价函数增长**下界**越**精确**

3. 大 $\Theta$ 符号（同阶），若m次多项式 $A(n)=a_mn^m+a_{m-1}n^{m-1}+\dotsb+a_1n+a_0$ ,则 $A(n)=\mathbf{\Theta}(n^m)$

    + 这里的等号类似 $\in$，把 $\mathbf{\Theta}(N^n)$ 理解成阶数**等于**n的函数族或多项式集合
    + $\Theta(n^m)$ 表示代价函数的增长率与 $c_0n^m\sim c_1n^m$ 一样快
    + 如果 $f(n)=O(g(n))$ 且 $f(n)=\Omega(g(n))$ ，则 $f(n)=\Theta(g(n))$

例题：求冒泡排序的时间复杂度

```cpp
void bubblesort(int arr[], int n) {
    for (int i = 0; i < n - 1; i++) {
        for (int j = 0; j < n - i - 1; j++) {
            if (arr[j] > arr[j + 1]) {
                // 交换 arr[j] 和 arr[j+1]
                int temp = arr[j];
                arr[j] = arr[j + 1];
                arr[j + 1] = temp;
            }
        }
    }
}
```

:::note[solution]

主要是两层嵌套循环，外层i从0到n-2，内层j从0到n-i-2，外层执行n-1次，内层执行
$$
(n-1)+(n-2)+\dotsb+1 = \frac{(n-1)n}{2}
$$
次，所以时间复杂度为$O(n^2)$

:::

例二：求阶乘的时间复杂度

```cpp
int factorial(int n) {
    if (n == 0 || n == 1) {
        return 1;
    }
    return n * factorial(n - 1);
}
```

:::note[solution]

递归调用n次，所以时间复杂度为 $O(n)$

:::

例三：二分法查找的复杂度

```cpp
int binarySearch(int arr[], int size, int target) {
    int left = 0;
    int right = size - 1;
    while (left <= right) {
        int mid = left + (right - left) / 2;
        if (arr[mid] == target) {
            return mid;
        } else if (arr[mid] < target) {
            left = mid + 1;
        } else {
            right = mid - 1;
        }
    }
    return -1;
}
```

:::note[solution]

每次循环将查找范围缩小一半，假设初始范围为n,经过k次循环后，范围变为 $\frac{n}{2^k}$ ,当范围缩小到1时，停止循环，即 $\frac{n}{2^k}=1$ ,解得 $k=\log_2 n$ ，所以时间复杂度为 $O(\log n)$ 这种“每次操作都将问题规模缩小一半”的算法，复杂度通常都是 $O(\log n)$ 。

:::

## 空间复杂性

空间复杂性是指算法在运行过程中需要的内存空间，包括变量、数据结构、函数调用栈等所占用的空间。
