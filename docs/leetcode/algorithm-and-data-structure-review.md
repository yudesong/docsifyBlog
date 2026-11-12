---
title: 算法与数据结构复习
tags: 算法
---

##  一、数组

##### 1.1 [剑指 Offer 03. 数组中重复的数字](https://leetcode-cn.com/problems/shu-zu-zhong-zhong-fu-de-shu-zi-lcof/)

>在一个长度为 n 的数组 nums 里的所有数字都在 0～n-1 的范围内。数组中某些数字是重复的，但不知道有几个数字重复了，也不知道每个数字重复了几次。请找出数组中任意一个重复的数字。

思路：
（1）哈希表 ，时间O(n)，空间O（n） 
（2）先排序，然后看相邻元素是否有相同的，有直接return。时间O(nlogn)了，空间O(1) 
（3）原地置换，将nums[i] 和nums[nums[i]] 进行交换知道nums[i] = i 为止，如果nums[i] == nums[nums[i]]则停止

```Java
public int findRepeatNumber(int[] nums) {
    HashSet<Integer> collections = new HashSet<>();
    for (int i = 0; i < nums.length; i++) {
        if (collections.contains(nums[i])) {
            return nums[i];
        } else {
            collections.add(nums[i]);
        }
    }
    return -1;
}


public int findRepeatNumber(int[] nums) {
    for (int i = 0; i < nums.length; i++) {
        while(nums[i] != i) {
            if (nums[i] == nums[nums[i]]) {
                return nums[i];
            }
            // 注意这里要保存nums[i]的值
            int temp = nums[i];
            nums[i] = nums[temp];
            nums[temp] = temp;
        }
    }
    return -1;
}
```

##### 1.2  [剑指 Offer 04. 二维数组中的查找](https://leetcode-cn.com/problems/er-wei-shu-zu-zhong-de-cha-zhao-lcof/)

>在一个 n * m 的二维数组中，每一行都按照从左到右递增的顺序排序，每一列都按照从上到下递增的顺序排序。请完成一个高效的函数，输入这样的一个二维数组和一个整数，判断数组中是否含有该整数。

```Java
class Solution {
    public boolean findNumberIn2DArray(int[][] matrix, int target) {
        if (matrix == null) return false;
        int row = matrix.length;
        if (row == 0) return false;
        int col = matrix[0].length;
        int r = 0, c = col - 1;
        while (r < row && c >= 0) {
            if (matrix[r][c] == target) return true;
            if (matrix[r][c] < target) {
                r++;
            } else {
                c--;
            }
        }
        return false;
    }
}
```

##### 1.3 [剑指 Offer 11. 旋转数组的最小数字](https://leetcode-cn.com/problems/xuan-zhuan-shu-zu-de-zui-xiao-shu-zi-lcof/)

>把一个数组最开始的若干个元素搬到数组的末尾，我们称之为数组的旋转。输入一个递增排序的数组的一个旋转，输出旋转数组的最小元素。例如，数组 [3,4,5,1,2] 为 [1,2,3,4,5] 的一个旋转，该数组的最小值为1。  

```Java
class Solution {
    public int minArray(int[] numbers) {
        int l = 0, r = numbers.length - 1;
        while (l < r) {
            int mid = (l + r) >>> 1;
            if (numbers[mid] > numbers[r]) l = mid + 1;
            else if (numbers[mid] < numbers[r]) r = mid;
            else r--;
        }
        return numbers[r];
    }
}
```

##### 1.4 [剑指 Offer 21. 调整数组顺序使奇数位于偶数前面](https://leetcode-cn.com/problems/diao-zheng-shu-zu-shun-xu-shi-qi-shu-wei-yu-ou-shu-qian-mian-lcof/)

> 输入一个整数数组，实现一个函数来调整该数组中数字的顺序，使得所有奇数位于数组的前半部分，所有偶数位于数组的后半部分。

```Java
class Solution {
    public int[] exchange(int[] nums) {
        int i = 0, j = nums.length - 1;
        while (i < j) {
            while (nums[j] % 2 == 0 && i < j) j--;
            while (nums[i] % 2 == 1 && i < j) i++;
            int t = nums[i];
            nums[i] = nums[j];
            nums[j] = t;
        }
        return nums;
    }
}
```

##### 1.5 [删除排序数组中的重复项](https://leetcode-cn.com/leetbook/read/top-interview-questions-easy/x2gy9m/)

> 给你一个有序数组 nums ，请你 原地 删除重复出现的元素，使每个元素 只出现一次 ，返回删除后数组的新长度。
> 不要使用额外的数组空间，你必须在 原地 修改输入数组 并在使用 O(1) 额外空间的条件下完成。

```Java
class Solution {
    public int removeDuplicates(int[] nums) {
        int i= 0;
        for (int j = 1; j < nums.length; j++) {
            if (nums[i] != nums[j]) {
                nums[++i] = nums[j];
            }
        }
        return i+1;
    }
}
```

##### 1.6 [剑指 Offer 39. 数组中出现次数超过一半的数字](https://leetcode-cn.com/problems/shu-zu-zhong-chu-xian-ci-shu-chao-guo-yi-ban-de-shu-zi-lcof/)

> 数组中有一个数字出现的次数超过数组长度的一半，请找出这个数字。你可以假设数组是非空的，并且给定的数组总是存在多数元素。

```Java
class Solution {
    public int majorityElement(int[] nums) {
        int count = 0;
        int card = 0;
        for (int i = 0; i < nums.length; i++) {
            if (count == 0) {
                card = nums[i];
                count ++;
            } else {
                if (card == nums[i]) count ++;
                else count --;
            }
        }
        return card;
    }
}
```

##### 1.7 [剑指 Offer 40. 最小的k个数](https://leetcode-cn.com/problems/zui-xiao-de-kge-shu-lcof/)

> 输入整数数组 `arr` ，找出其中最小的 `k` 个数。例如，输入4、5、1、6、2、7、3、8这8个数字，则最小的4个数字是1、2、3、4。

```Java
class Solution {
    public int[] getLeastNumbers(int[] arr, int k) {
        if (k == 0) return new int[]{};
        Queue<Integer> queue = new PriorityQueue<>((t1, t2) -> t2 - t1);
        for (int i = 0; i < arr.length; i++) {
            if (queue.size() < k) {
                queue.offer(arr[i]);
            } else {
                if (arr[i] < queue.peek()) {
                    queue.poll();
                    queue.offer(arr[i]);
                }
            }
        }
        int[] ret = new int[k];
        for (int i = 0; i < k; i++) {
            ret[i] = queue.poll();
        }
        return ret;
    }
}
```

##### 1.8 [剑指 Offer 45. 把数组排成最小的数](https://leetcode-cn.com/problems/ba-shu-zu-pai-cheng-zui-xiao-de-shu-lcof/)

> 输入一个非负整数数组，把数组里所有数字拼接起来排成一个数，打印能拼接出的所有数字中最小的一个。

方法一：
```java
class Solution {
    public String minNumber(int[] nums) {
        String[] strs = new String[nums.length];
        for(int i = 0; i < nums.length; i++)
            strs[i] = String.valueOf(nums[i]);
        Arrays.sort(strs, (x, y) -> (x + y).compareTo(y + x));
        StringBuilder res = new StringBuilder();
        for(String s : strs)
            res.append(s);
        return res.toString();
    }
}
```

方法二：
```Java
class Solution {
    public String minNumber(int[] nums) {
        String[] strs = new String[nums.length];
        for(int i = 0; i < nums.length; i++)
            strs[i] = String.valueOf(nums[i]);
        quickSort(strs, 0, strs.length - 1);
        StringBuilder res = new StringBuilder();
        for(String s : strs)
            res.append(s);
        return res.toString();
    }
    void quickSort(String[] strs, int l, int r) {
        if(l >= r) return;
        int i = l, j = r;
        String tmp = strs[i];
        while(i < j) {
            while((strs[j] + strs[l]).compareTo(strs[l] + strs[j]) >= 0 && i < j) j--;
            while((strs[i] + strs[l]).compareTo(strs[l] + strs[i]) <= 0 && i < j) i++;
            tmp = strs[i];
            strs[i] = strs[j];
            strs[j] = tmp;
        }
        strs[i] = strs[l];
        strs[l] = tmp;
        quickSort(strs, l, i - 1);
        quickSort(strs, i + 1, r);
    }
}
```

##### 1.9 [121. 买卖股票的最佳时机](https://leetcode-cn.com/problems/best-time-to-buy-and-sell-stock/)

>给定一个数组 prices ，它的第 i 个元素 prices[i] 表示一支给定股票第 i 天的价格。
>你只能选择 **某一天 **买入这只股票，并选择在 **未来的某一个不同的日子 **卖出该股票。设计一个算法来计算你所能获取的最大利润。
>返回你可以从这笔交易中获取的最大利润。如果你不能获取任何利润，返回 0。


```java
class Solution {
    public int maxProfit(int[] prices) {
        int minPrice = Integer.MAX_VALUE;
        int maxPrice = 0;
        for (int i = 0; i < prices.length; i++) {
            if (prices[i] < minPrice) {
                minPrice = prices[i];
            }
            if (prices[i] - minPrice > maxPrice) {
                maxPrice = prices[i] - minPrice;
            }
        }
        return maxPrice;
    }
}
```

##### 1.10 [剑指 Offer 53 - I. 在排序数组中查找数字 I](https://leetcode-cn.com/problems/zai-pai-xu-shu-zu-zhong-cha-zhao-shu-zi-lcof/)

> 统计一个数字在排序数组中出现的次数。
>
> **示例 1:**
>
> ```
> 输入: nums = [5,7,7,8,8,10], target = 8
> 输出: 2
> ```

```java
class Solution {
    public int search(int[] nums, int target) {
        return helper(nums, target) - helper(nums, target - 1);
    }
    int helper(int[] nums, int tar) {
        int i = 0, j = nums.length - 1;
        while(i <= j) {
            int m = (i + j) / 2;
            if(nums[m] <= tar) i = m + 1;
            else j = m - 1;
        }
        return i;
    }
}
```

##### 1.11 [189. 旋转数组](https://leetcode-cn.com/problems/rotate-array/)

> 给定一个数组，将数组中的元素向右移动 `k` 个位置，其中 `k` 是非负数。
>
> ```
> 输入: nums = [1,2,3,4,5,6,7], k = 3
> 输出: [5,6,7,1,2,3,4]
> ```

```java
class Solution {
    public void rotate(int[] nums, int k) {
        k %= nums.length;
        reverse(nums, 0, nums.length - 1);
        reverse(nums, 0, k - 1);
        reverse(nums, k, nums.length - 1);
    }

    public void reverse(int[] nums, int start, int end) {
        while (start < end) {
            int temp = nums[start];
            nums[start] = nums[end];
            nums[end] = temp;
            start += 1;
            end -= 1;
        }
    }
}
```

##### 1.12 [剑指 Offer 29. 顺时针打印矩阵](https://leetcode-cn.com/problems/shun-shi-zhen-da-yin-ju-zhen-lcof/)

```java
class Solution {
    public int[] spiralOrder(int[][] matrix) {
        if (matrix == null) return new int[]{};
        int row = matrix.length;
        if (row == 0) return new int[]{};
        int col = matrix[0].length;
        int[] ret = new int[row * col];
        int t = 0;
        int left = 0, right = col - 1, top = 0, bottom = row - 1;
        while (true) {
            // 左到右
            for (int c = left; c <= right; c++)  ret[t++] = matrix[top][c];
            if (++top > bottom) break;
            // 上到下
            for (int c = top; c <= bottom; c++)  ret[t++] = matrix[c][right];
            if (--right < left) break;
            // 右到左
            for(int c = right; c >= left ; c--)  ret[t++] = matrix[bottom][c];
            if (--bottom < top) break;
            // 下到上
            for (int c = bottom; c >= top; c--)  ret[t++] = matrix[c][left];
            if (++left > right) break;
        }
        return ret;
    }
}
```

##### 1.13 [41. 缺失的第一个正数](https://leetcode-cn.com/problems/first-missing-positive/)

> 给你一个未排序的整数数组 `nums` ，请你找出其中没有出现的最小的正整数。
>
> ```
> 输入：nums = [3,4,-1,1]
> 输出：2
> ```

```java
class Solution {
    public int firstMissingPositive(int[] nums) {
        int n = nums.length;
        for (int i = 0; i < n; ++i) {
            while (nums[i] > 0 && nums[i] <= n && nums[nums[i] - 1] != nums[i]) {
                int temp = nums[nums[i] - 1];
                nums[nums[i] - 1] = nums[i];
                nums[i] = temp;
            }
        }
        for (int i = 0; i < n; ++i) {
            if (nums[i] != i + 1) {
                return i + 1;
            }
        }
        return n + 1;
    }
}
```

##### 1.14 [剑指 Offer 57 - II. 和为s的连续正数序列](https://leetcode-cn.com/problems/he-wei-sde-lian-xu-zheng-shu-xu-lie-lcof/)

>输入一个正整数 target ，输出所有和为 target 的连续正整数序列（至少含有两个数）。
>
>序列内的数字由小到大排列，不同序列按照首个数字从小到大排列。

```java
class Solution {
    public int[][] findContinuousSequence(int target) {
        List<int[]> vec = new ArrayList<int[]>();
        for (int l = 1, r = 2; l < r;) {
            int sum = (l + r) * (r - l + 1) / 2;
            if (sum == target) {
                int[] res = new int[r - l + 1];
                for (int i = l; i <= r; ++i) {
                    res[i - l] = i;
                }
                vec.add(res);
                l++;
            } else if (sum < target) {
                r++;
            } else {
                l++;
            }
        }
        return vec.toArray(new int[vec.size()][]);
    }
}
```

##### 1.15 [剑指 Offer 41. 数据流中的中位数](https://leetcode-cn.com/problems/shu-ju-liu-zhong-de-zhong-wei-shu-lcof/)

>如何得到一个数据流中的中位数？如果从数据流中读出奇数个数值，那么中位数就是所有数值排序之后位于中间的数值。如果从数据流中读出偶数个数值，那么中位数就是所有数值排序之后中间两个数的平均值。

```java
class MedianFinder {
    Queue<Integer> A, B;
    public MedianFinder() {
        A = new PriorityQueue<>(); // 小顶堆，保存较大的一半
        B = new PriorityQueue<>((x, y) -> (y - x)); // 大顶堆，保存较小的一半
    }
    public void addNum(int num) {
        if(A.size() != B.size()) {
            A.add(num);
            B.add(A.poll());
        } else {
            B.add(num);
            A.add(B.poll());
        }
    }
    public double findMedian() {
        return A.size() != B.size() ? A.peek() : (A.peek() + B.peek()) / 2.0;
    }
}
```

##### 1.26 [合并两个有序数组](https://leetcode.cn/problems/merge-sorted-array/)
>给你两个按 非递减顺序 排列的整数数组 nums1 和 nums2，另有两个整数 m 和 n ，分别表示 nums1 和 nums2 中的元素数目。
>请你 合并 nums2 到 nums1 中，使合并后的数组同样按 非递减顺序 排列。
>注意：最终，合并后数组不应由函数返回，而是存储在数组 nums1 中。为了应对这种情况，nums1 的初始长度为 m + n，其中前 m 个元素表示应合并的元素，后 n 个元素为 0 ，应忽略。nums2 的长度为 n 。

```java
public void merge(int[] nums1, int m, int[] nums2, int n) {
    int t = m + n - 1;
    m--;
    n--;
    while(n >= 0) {
    		// 优先移动num1数组
        while(m >=0 && nums1[m] > nums2[n]) {
            nums1[t--] = nums1[m--];
        }
        nums1[t--] = nums2[n--]; // 循环退出条件
    }
}

class Solution {
    public void merge(int[] nums1, int m, int[] nums2, int n) {
        int p1 = m - 1, p2 = n - 1;
        int tail = m + n - 1;
        int cur;
        while (p1 >= 0 || p2 >= 0) {
            if (p1 == -1) {
                cur = nums2[p2--];
            } else if (p2 == -1) {
                cur = nums1[p1--];
            } else if (nums1[p1] > nums2[p2]) {
                cur = nums1[p1--];
            } else {
                cur = nums2[p2--];
            }
            nums1[tail--] = cur;
        }
    }
}
```

##### 1.27 [移除元素](https://leetcode.cn/problems/remove-element/description/?envType=study-plan-v2&envId=top-interview-150)
>给你一个数组 nums 和一个值 val，你需要 原地 移除所有数值等于 val 的元素，并返回移除后数组的新长度。
>
>不要使用额外的数组空间，你必须仅使用 O(1) 额外空间并 原地 修改输入数组。
>
>元素的顺序可以改变。你不需要考虑数组中超出新长度后面的元素。

```java
public int removeElement(int[] nums, int val) {
    int i = 0;
    for (int j = 0; j < nums.length; j++) {
        if (nums[j] != val) {
            nums[i++] = nums[j];
        }
    }
    return i;
}
```

##### 1.28 [验证回文串](https://leetcode.cn/problems/valid-palindrome/description/?envType=study-plan-v2&envId=top-interview-150)
>如果在将所有大写字符转换为小写字符、并移除所有非字母数字字符之后，短语正着读和反着读都一样。则可以认为该短语是一个 回文串 。
>
>字母和数字都属于字母数字字符。
>给你一个字符串 s，如果它是 回文串 ，返回 true ；否则，返回 false 。

```java
public boolean isPalindrome(String s) {
    if (s.length() == 1) return true;
    int l = 0;
    int r = s.length() - 1;
    while(l < r) {
        while(l < r && !Character.isLetterOrDigit(s.charAt(l))) {
            l++;
        }

        while (l < r && !Character.isLetterOrDigit(s.charAt(r))) {
            r--;
        }

        if (l < r) {
            if (Character.toLowerCase(s.charAt(l)) == Character.toLowerCase(s.charAt(r))) {
                l++;
                r--;
            } else {
                return false;
            }
        }
    }
    return true;
}
```


## 二、字符串

##### 2.1 [剑指 Offer 05. 替换空格](https://leetcode-cn.com/problems/ti-huan-kong-ge-lcof/)

##### 2.2 [14. 最长公共前缀](https://leetcode-cn.com/problems/longest-common-prefix/)

>编写一个函数来查找字符串数组中的最长公共前缀。如果不存在公共前缀，返回空字符串 `""`。
>
>```
>输入：strs = ["flower","flow","flight"]
>输出："fl"
>```

```java
class Solution {
    public String longestCommonPrefix(String[] strs) {
        String res = strs[0];
        for (int i = 1; i < strs.length; i++) {
            int j = 0;
            while(j < res.length()  && j < strs[i].length() && res.charAt(j) == strs[i].charAt(j)) {
                j++;
            }
            res = res.substring(0, j);
        }
        return res;
    }
}
```

##### 2.3 [无重复字符的最长子串](https://leetcode-cn.com/problems/longest-substring-without-repeating-characters/)

>给定一个字符串，请你找出其中不含有重复字符的 **最长子串** 的长度。
>
>```
>输入: s = "abcabcbb"
>输出: 3 
>解释: 因为无重复字符的最长子串是 "abc"，所以其长度为 3。
>```

```java
class Solution {
    public int lengthOfLongestSubstring(String s) {
        // 哈希集合，记录每个字符是否出现过
        Set<Character> occ = new HashSet<Character>();
        int n = s.length();
        // 右指针，初始值为 -1，相当于我们在字符串的左边界的左侧，还没有开始移动
        int rk = -1, ans = 0;
        for (int i = 0; i < n; ++i) {
            if (i != 0) {
                // 左指针向右移动一格，移除一个字符
                occ.remove(s.charAt(i - 1));
            }
            while (rk + 1 < n && !occ.contains(s.charAt(rk + 1))) {
                // 不断地移动右指针
                occ.add(s.charAt(rk + 1));
                ++rk;
            }
            // 第 i 到 rk 个字符是一个极长的无重复字符子串
            ans = Math.max(ans, rk - i + 1);
        }
        return ans;
    }
}
```


##### 2.5 [字符串的排列](https://leetcode.cn/problems/permutation-in-string/)
>给你两个字符串 s1 和 s2 ，写一个函数来判断 s2 是否包含 s1 的排列。如果是，返回 true ；否则，返回 false 。

>换句话说，s1 的排列之一是 s2 的 子串 。
>输入：s1 = "ab" s2 = "eidbaooo"
>输出：true
>解释：s2 包含 s1 的排列之一 ("ba").

```java
class Solution {
  	// 滑动窗口
    public boolean checkInclusion(String s1, String s2) {
        int m = s1.length();
        int n = s2.length();
        if (m > n) {
            return false;
        }
        int[] array1 = new int[26];
        int[] array2 = new int[26];
        for (int i = 0; i < m; i++) {
            ++array1[s1.charAt(i) - 'a'];
            ++array2[s2.charAt(i) - 'a'];
        }
        if (Arrays.equals(array1, array2)) {
            return true;
        }
        for (int j = m; j < n; j++) {
            ++array2[s2.charAt(j) - 'a'];
            --array2[s2.charAt(j - m) - 'a'];
            if (Arrays.equals(array1, array2)) {
                return true;
            }
        }
        return false;
    }
}
```



##### 2.6 [5. 最长回文子串](https://leetcode-cn.com/problems/longest-palindromic-substring/)

> 给你一个字符串 `s`，找到 `s` 中最长的回文子串。
>
> ```
> 输入：s = "babad"
> 输出："bab"
> 解释："aba" 同样是符合题意的答案。
> ```

```java
class Solution {
  	// 暴力算法
    public String longestPalindrome(String s) {
        int length = s.length();
        char[] array = s.toCharArray();
        int begin = 0;
        int maxLen = 1;
      	// 遍历字符串i..j 是否为回文串
        for (int i = 0; i < length; i++) {
            for (int  j = i + 1; j < length; j++) {
                if (j - i + 1 > maxLen && isPalindrome(array, i, j)) {
                    maxLen = j - i + 1;
                    begin = i;
                }
            }
        }
        return s.substring(begin, begin + maxLen);
    }

    private boolean isPalindrome(char[] s, int left, int right) {
        while(left < right) {
            if (s[left] != s[right]) {
                return false;
            }
            left++;
            right--;
        }
        return true;
    }
  
  	// 动态规划 
  	// dp[i][j] 表示从字符串i..j是否为回文串
  	public String longestPalindrome(String s) {
        int length = s.length();
        boolean[][] dp = new boolean[length][length];
        for (int i = 0; i < length; i++) {
            dp[i][i] = true;
        }
        int maxLen = 1;
        int begin = 0;
        char[] charArray = s.toCharArray();
        for (int L = 2; L <= length; L++) {
            for (int i = 0; i < length; i++) {
                int j = i + L - 1; // 字符串右边界
                if (j >= length) {
                    break;
                }
                if (charArray[i] != charArray[j]) {
                    dp[i][j] = false;
                } else {
                    if (j - i < 3) {
                        dp[i][j] = true;
                    } else {
                        dp[i][j] = dp[i + 1][j - 1];
                    }
                }
                if (j - i + 1 > maxLen && dp[i][j] == true) {
                    maxLen = j - i + 1;
                    begin = i;
                }
            }
        }
        return s.substring(begin, begin + maxLen);
    }
  	
}
```



##### 2.5 [找出字符串中第一个匹配项的下标](https://leetcode.cn/problems/find-the-index-of-the-first-occurrence-in-a-string/)

>给你两个字符串 haystack 和 needle ，请你在 haystack 字符串中找出 needle 字符串的第一个匹配项的下标（下标从 0 开始）。如果 needle 不是 haystack 的一部分，则返回  -1 。

```java
class Solution {
  	// 朴素匹配算法
    public int strStr1(String haystack, String needle) {
        for (int i = 0; i < haystack.length(); i++) {
            int index = i;
            int j = 0;
            while (j < needle.length() && index < haystack.length() && haystack.charAt(index) == needle.charAt(j)) {
                index++;
                j++;
            }
            if (j == needle.length()) return i;
        }
        return -1;
    }
    
  	// KMP 算法
  	
  
  
    
}
```


## 三、栈与队列

##### 3.1 [剑指 Offer 09. 用两个栈实现队列](https://leetcode-cn.com/problems/yong-liang-ge-zhan-shi-xian-dui-lie-lcof/)

>用两个栈实现一个队列。队列的声明如下，请实现它的两个函数 appendTail 和 deleteHead ，分别完成在队列尾部插入整数和在队列头部删除整数的功能。(若队列中没有元素，deleteHead 操作返回 -1 )

```Java
class CQueue {
    private Stack<Integer> mDataStack;
    public CQueue() {
        mDataStack = new Stack<>();
    }
    
    public void appendTail(int value) {
        Stack<Integer> tempStack = new Stack<>();
        while (!mDataStack.isEmpty()) {
            tempStack.add(mDataStack.pop());
        }
        tempStack.add(value);
        while (!tempStack.isEmpty()) {
            mDataStack.add(tempStack.pop());
        }
    }
    
    public int deleteHead() {
        if (mDataStack.size() == 0) return -1;
        return mDataStack.pop();
    }
}
```

##### 3.2 [面试题30. 包含min函数的栈](https://leetcode-cn.com/problems/bao-han-minhan-shu-de-zhan-lcof/)

> 定义栈的数据结构，请在该类型中实现一个能够得到栈的最小元素的 min 函数在该栈中，调用 min、push 及 pop 的时间复杂度都是 O(1)。

```Java
class MinStack {
    private Stack<Integer> mDataStack = null;
    private Stack<Integer> mTempStack = null;

    public MinStack() {
        mDataStack = new Stack<>();
        mTempStack = new Stack<>();
    }
    
    public void push(int x) {
        mDataStack.push(x);
        if (mTempStack.isEmpty()) mTempStack.push(x);
        else {
            int t = mTempStack.peek();
            if (x < t) {
                mTempStack.push(x);
            } else {
                mTempStack.push(t);
            }
        }
    }
    
    public void pop() {
        mDataStack.pop();
        mTempStack.pop();
    }
    
    public int top() {
        return mDataStack.peek();
    }
    
    public int min() {
        return mTempStack.peek();
    }
}
```

##### 3.3 [剑指 Offer 31. 栈的压入、弹出序列](https://leetcode-cn.com/problems/zhan-de-ya-ru-dan-chu-xu-lie-lcof/)

> 输入两个整数序列，第一个序列表示栈的压入顺序，请判断第二个序列是否为该栈的弹出顺序。假设压入栈的所有数字均不相等。例如，序列 {1,2,3,4,5} 是某栈的压栈序列，序列 {4,5,3,2,1} 是该压栈序列对应的一个弹出序列，但 {4,3,5,1,2} 就不可能是该压栈序列的弹出序列。
>

```Java
class Solution {
    public boolean validateStackSequences(int[] pushed, int[] popped) {
        int j = 0;
        Stack<Integer> stack = new Stack<>();
        for (int i = 0; i < pushed.length; i++) {
            stack.push(pushed[i]);
            while ((j < popped.length) && !stack.isEmpty() && popped[j] == stack.peek()) {
                j++;
                stack.pop();
            }
        }
        return stack.isEmpty();
    }
}
```

##### 3.4 [剑指 Offer 59 - I. 滑动窗口的最大值](https://leetcode-cn.com/problems/hua-dong-chuang-kou-de-zui-da-zhi-lcof/)

>给定一个数组 `nums` 和滑动窗口的大小 `k`，请找出所有滑动窗口里的最大值。
>输入: nums = [1,3,-1,-3,5,3,6,7], 和 k = 3
>输出: [3,3,5,5,6,7] 
>解释: 
>  滑动窗口的位置                最大值
>---------------               -----
>[1  3  -1] -3  5  3  6  7       3
> 1 [3  -1  -3] 5  3  6  7       3
> 1  3 [-1  -3  5] 3  6  7       5
> 1  3  -1 [-3  5  3] 6  7       5
> 1  3  -1  -3 [5  3  6] 7       6
> 1  3  -1  -3  5 [3  6  7]      7

```Java
public class Solution {
    public ArrayList<Integer> maxInWindows(int [] num, int size){
        ArrayList<Integer> res=new ArrayList<>();
        if(num==null || num.length<1 || size<=0 || size>num.length)
            return res;
        Deque<Integer> queue=new LinkedList<>();
        for(int i = 0;i < num.length; i++){
            while(!queue.isEmpty() && queue.peek() < i - size + 1) {
                queue.poll(); // 超出范围的去掉
            }
            // 当前值大于之前的值，之前的不可能是最大值，可以删掉
            while(!queue.isEmpty() && num[i] >= num[queue.getLast()]) {
                queue.removeLast();
            }
            queue.add(i);
            if(i >= size - 1){ //此时开始是第一个滑动窗口
                res.add(num[queue.peek()]);
            }
        }
        return res;
    }
}
```

##### 3.5 [225. 用队列实现栈](https://leetcode-cn.com/problems/implement-stack-using-queues/)

> 请你仅使用两个队列实现一个后入先出（LIFO）的栈，并支持普通队列的全部四种操作（`push`、`top`、`pop` 和 `empty`）。

```java
class MyStack {
    private Queue<Integer> queue;
    private Queue<Integer> tempQueue;

    public MyStack() {
        queue = new LinkedList<>();
        tempQueue = new LinkedList<>();
    }
    
    public void push(int x) {
        while(!queue.isEmpty()) {
            tempQueue.offer(queue.poll());
        }
        queue.offer(x);
        while(!tempQueue.isEmpty()) {
            queue.offer(tempQueue.poll());
        }
    }
    
    public int pop() {
        return queue.poll();
    }
    
    public int top() {
        return queue.peek();
    }

    public boolean empty() {
        return queue.isEmpty();
    }
}
```

##### 3.6 [4. 寻找两个正序数组的中位数](https://leetcode-cn.com/problems/median-of-two-sorted-arrays/)

> 给定两个大小分别为 `m` 和 `n` 的正序（从小到大）数组 `nums1` 和 `nums2`。请你找出并返回这两个正序数组的 **中位数** 。
>
> ```
> 输入：nums1 = [1,3], nums2 = [2]
> 输出：2.00000
> 解释：合并数组 = [1,2,3] ，中位数 2
> ```

```java

```

##### 3.7 [31. 下一个排列](https://leetcode-cn.com/problems/next-permutation/)

>实现获取 下一个排列 的函数，算法需要将给定数字序列重新排列成字典序中下一个更大的排列。
>如果不存在下一个更大的排列，则将数字重新排列成最小的排列（即升序排列）。
>必须**原地**修改，只允许使用额外常数空间。
>
>```
>输入：nums = [1,2,3]
>输出：[1,3,2]
>```

```java
class Solution {
    public void nextPermutation(int[] nums) {
        int i = nums.length - 2;
        while (i >= 0 && nums[i] >= nums[i + 1]) {
            i--;
        }
        if (i >= 0) {
            int j = nums.length - 1;
            while (j >= 0 && nums[i] >= nums[j]) {
                j--;
            }
            swap(nums, i, j);
        }
        reverse(nums, i + 1);
    }

    public void swap(int[] nums, int i, int j) {
        int temp = nums[i];
        nums[i] = nums[j];
        nums[j] = temp;
    }

    public void reverse(int[] nums, int start) {
        int left = start, right = nums.length - 1;
        while (left < right) {
            swap(nums, left, right);
            left++;
            right--;
        }
    }
}
```



#### 3.8 每日温度 

>请根据每日 气温 列表，重新生成一个列表。对应位置的输出为：要想观测到更高的气温，至少需要等待的天数。如果气温在这之后都不会升高，请在该位置用 0 来代替。
>
>例如，给定一个列表 temperatures = [73, 74, 75, 71, 69, 72, 76, 73]，你的输出应该是 [1, 1, 4, 2, 1, 1, 0, 0]。

```java
class Solution {
    public int[] dailyTemperatures(int[] T) {
        int[] ret = new int[T.length];
        Stack<Integer> stack = new Stack<>();
        for (int i = 0; i < T.length; i++) {
            while(!stack.isEmpty() && T[i] > T[stack.peek()]) {
                int pos = stack.pop();
                ret[pos] = i - pos;
            }
            stack.push(i);
        }
        return ret;
    }
}
```







## 四、链表

##### 4.1 [剑指 Offer 06. 从尾到头打印链表](https://leetcode-cn.com/problems/cong-wei-dao-tou-da-yin-lian-biao-lcof/)

##### 4.2 [剑指 Offer 18. 删除链表的节点](https://leetcode-cn.com/problems/shan-chu-lian-biao-de-jie-dian-lcof/)

>给定单向链表的头指针和一个要删除的节点的值，定义一个函数删除该节点。返回删除后的链表的头节点。

```Java
class Solution {
    public ListNode deleteNode(ListNode head, int val) {
        ListNode p = head;
        if (p.val == val) {
            head = head.next;
            return head;
        }
        ListNode prev = p;
        while(p != null && p.val != val) {
            prev = p;
            p = p.next;
        }
        prev.next = p.next;
        return head;
    }
}
```

##### 4.3 [剑指 Offer 22. 链表中倒数第k个节点](https://leetcode-cn.com/problems/lian-biao-zhong-dao-shu-di-kge-jie-dian-lcof/)

> 输入一个链表，输出该链表中倒数第k个节点。为了符合大多数人的习惯，本题从1开始计数，即链表的尾节点是倒数第1个节点。

```Java
class Solution {
    public ListNode getKthFromEnd(ListNode head, int k) {
        if (head == null) return head;
        ListNode fast = head, slow = head;
        for (int i = 0; i < k; i++) {
            if (fast == null) return null;
            fast = fast.next;
        }
        while (fast != null) {
            fast = fast.next;
            slow = slow.next;
        }
        return slow;
    }
}
```

##### 4.4 [剑指 Offer 24. 反转链表](https://leetcode-cn.com/problems/fan-zhuan-lian-biao-lcof/)

> 定义一个函数，输入一个链表的头节点，反转该链表并输出反转后链表的头节点。

```Java
class Solution {
    public ListNode reverseList(ListNode head) {
        ListNode prev = null;
        ListNode curr = head;
        while(curr != null) {
            ListNode next = curr.next;
            curr.next = prev;
            prev = curr;
            curr = next;
        }
        return prev;
    }
}
```

##### 4.5 [剑指 Offer 25. 合并两个排序的链表](https://leetcode-cn.com/problems/he-bing-liang-ge-pai-xu-de-lian-biao-lcof/)

> 输入两个递增排序的链表，合并这两个链表并使新链表中的节点仍然是递增排序的。

```Java
class Solution {
    public ListNode mergeTwoLists(ListNode l1, ListNode l2) {
        ListNode newNode = new ListNode(-1);
        ListNode tempHead = newNode;
        ListNode p = l1, q = l2;
        while (p != null && q != null) {
            if (p.val > q.val) {
                newNode.next = q;
                q = q.next;
                newNode = newNode.next;
            } else {
                newNode.next = p;
                p = p.next;
                newNode = newNode.next;
            }
        }
        if (p != null) newNode.next = p;
        if (q != null) newNode.next = q;
        return tempHead.next;
    }
}
```

##### 4.6 [剑指 Offer 52. 两个链表的第一个公共节点](https://leetcode-cn.com/problems/liang-ge-lian-biao-de-di-yi-ge-gong-gong-jie-dian-lcof/)

> 输入两个链表，找出它们的第一个公共节点。

```Java
public class Solution {
    public ListNode getIntersectionNode(ListNode headA, ListNode headB) {
        if (headA == null || headB == null) return null;
        ListNode p = headA, q = headB;
        while(p != q) {
            p = (p !=null ? p.next: headB);
            q = (q != null ? q.next: headA);
        }
        return p;
    }
}
```

##### 4.7 [单链表相加]()https://leetcode.cn/problems/add-two-numbers/

>给你两个 非空 的链表，表示两个非负的整数。它们每位数字都是按照 逆序 的方式存储的，并且每个节点只能存储 一位 数字。

>请你将两个数相加，并以相同形式返回一个表示和的链表。

>你可以假设除了数字 0 之外，这两个数都不会以 0 开头。

```java
class Solution {
    public ListNode addTwoNumbers(ListNode l1, ListNode l2) {
        ListNode dummyNode = new ListNode(-1);
        ListNode temp = dummyNode;
        int carry = 0;
        ListNode p = l1, q = l2;
        while(p != null || q != null) {
            int num1 = p != null? p.val : 0;
            int num2 = q != null? q.val : 0;
            int sum = num1 + num2 + carry;
            if (sum >= 10) {
                sum -= 10;
                carry = 1;
            } else {
                carry = 0;
            }

            if (dummyNode.next == null) {
                dummyNode.next = new ListNode(sum);
                temp = dummyNode.next;
            } else {
                temp.next = new ListNode(sum);  
                temp = temp.next;              
            }
            
            p = (p != null)? p.next:null;
            q = (q != null)? q.next:null;
        }

        if (carry != 0) {
            temp.next = new ListNode(1);
        }

        return dummyNode.next;
    }
}
```

##### 4.8 [环形链表 II](https://leetcode.cn/problems/linked-list-cycle-ii/)

> 给定一个链表的头节点  `head` ，返回链表开始入环的第一个节点。 *如果链表无环，则返回 `null`。*
>
> 如果链表中有某个节点，可以通过连续跟踪 `next` 指针再次到达，则链表中存在环。 为了表示给定链表中的环，评测系统内部使用整数 `pos` 来表示链表尾连接到链表中的位置（**索引从 0 开始**）。如果 `pos` 是 `-1`，则在该链表中没有环。**注意：`pos` 不作为参数进行传递**，仅仅是为了标识链表的实际情况。
>
> **不允许修改** 链表。
>
> 
>
> **示例 1：**
>
> ![img](https://assets.leetcode.com/uploads/2018/12/07/circularlinkedlist.png)

```java
public class Solution {
    public ListNode detectCycle(ListNode head) {
        ListNode fast = head, slow = head;
        while (fast != null && fast.next != null) {
            fast = fast.next.next;
            slow = slow.next;
            if (fast == slow) {
                while (slow != head) {
                    slow = slow.next;
                    head = head.next;
                }
                return slow;
            }
        }
        return null;
    }
}
```



#### 4.9 [143. 重排链表](https://leetcode.cn/problems/reorder-list/)

>给定一个单链表 `L` 的头节点 `head` ，单链表 `L` 表示为：
>
>```
>L0 → L1 → … → Ln - 1 → Ln
>```
>
>请将其重新排列后变为：
>
>```
>L0 → Ln → L1 → Ln - 1 → L2 → Ln - 2 → …
>```
>
>不能只是单纯的改变节点内部的值，而是需要实际的进行节点交换。
>
> 
>
>**示例 1：**
>
>![img](https://pic.leetcode-cn.com/1626420311-PkUiGI-image.png)
>
>```
>输入：head = [1,2,3,4]
>输出：[1,4,2,3]
>```
>
>

```
class Solution {
    public void reorderList(ListNode head) {
        if (head == null) {
            return;
        }
        ListNode mid = middleNode(head);
        ListNode l1 = head;
        ListNode l2 = mid.next;
        mid.next = null;
        l2 = reverseList(l2);
        mergeList(l1, l2);
    }

    public ListNode middleNode(ListNode head) {
        ListNode slow = head;
        ListNode fast = head;
        while (fast.next != null && fast.next.next != null) {
            slow = slow.next;
            fast = fast.next.next;
        }
        return slow;
    }

    public ListNode reverseList(ListNode head) {
        ListNode prev = null;
        ListNode curr = head;
        while (curr != null) {
            ListNode nextTemp = curr.next;
            curr.next = prev;
            prev = curr;
            curr = nextTemp;
        }
        return prev;
    }

    public void mergeList(ListNode l1, ListNode l2) {
        ListNode l1_tmp;
        ListNode l2_tmp;
        while (l1 != null && l2 != null) {
            l1_tmp = l1.next;
            l2_tmp = l2.next;

            l1.next = l2;
            l1 = l1_tmp;

            l2.next = l1;
            l2 = l2_tmp;
        }
    }
}
```



3.10 [19. 删除链表的倒数第 N 个结点](https://leetcode.cn/problems/remove-nth-node-from-end-of-list/)

>给你一个链表，删除链表的倒数第 `n` 个结点，并且返回链表的头结点。
>
> 
>
>**示例 1：**
>
>![img](https://assets.leetcode.com/uploads/2020/10/03/remove_ex1.jpg)
>
>```
>输入：head = [1,2,3,4,5], n = 2
>输出：[1,2,3,5]
>```
>
>

```
class Solution {
    public ListNode removeNthFromEnd(ListNode head, int n) {
        ListNode dummy = new ListNode(0, head);
        ListNode first = head;
        ListNode second = dummy;
        for (int i = 0; i < n; ++i) {
            first = first.next;
        }
        while (first != null) {
            first = first.next;
            second = second.next;
        }
        second.next = second.next.next;
        ListNode ans = dummy.next;
        return ans;
    }
}
```



3.11 面试的时候遇到的一道题，题目本身很简单，但在一个细节上被面试官拷打了好久也没有解决：输入n，生成长度为n的链表，节点的值随便，当n为0的时候返回一个空指针。
面试官要求我不能使用if去判断n大小，也不能提前生成哨兵节点，使用一个通用的while循环来生成任意长度的链表。

```
ListNode init(int n){
    ListNode ptr1 = null, ptr2 = null;
    while (n > 0) {
        ptr1 = new node();
        ptr1 -> next = ptr2;
        ptr2 = ptr1;
        n--;
    }
    return ptr1;
}
```

[82. 删除排序链表中的重复元素 II](https://leetcode.cn/problems/remove-duplicates-from-sorted-list-ii/)

>给定一个已排序的链表的头 `head` ， *删除原始链表中所有重复数字的节点，只留下不同的数字* 。返回 *已排序的链表* 。
>
>**示例 1：**
>
>![img](https://assets.leetcode.com/uploads/2021/01/04/linkedlist1.jpg)
>
>```
>输入：head = [1,2,3,3,4,4,5]
>输出：[1,2,5]
>```

```



```

[24. 两两交换链表中的节点](https://leetcode.cn/problems/swap-nodes-in-pairs/)

给你一个链表，两两交换其中相邻的节点，并返回交换后链表的头节点。你必须在不修改节点内部的值的情况下完成本题（即，只能进行节点交换）。

 

**示例 1：**

![img](https://assets.leetcode.com/uploads/2020/10/03/swap_ex1.jpg)

```
输入：head = [1,2,3,4]
输出：[2,1,4,3]
```

```
class Solution {
    public ListNode swapPairs(ListNode head) {
        ListNode dummy = new ListNode(-1, head);
        ListNode temp = dummy;
        while (temp.next != null && temp.next.next != null) {
            ListNode node1 = temp.next;
            ListNode node2 = temp.next.next;
            temp.next = node2;
            node1.next = node2.next;
            node2.next = node1;
            temp = node1;
        }
        return dummy.next;
    }
}
```



[148. 排序链表](https://leetcode.cn/problems/sort-list/)

>给你链表的头结点 `head` ，请将其按 **升序** 排列并返回 **排序后的链表** 。
>
> 
>
>**示例 1：**
>
>![img](https://assets.leetcode.com/uploads/2020/09/14/sort_list_1.jpg)
>
>```
>输入：head = [4,2,1,3]
>输出：[1,2,3,4]
>```
>
>



```
class Solution {
    public ListNode sortList(ListNode head) {
        ListNode dummy = new ListNode(-1);
        ListNode p = head;
        while (p != null) {
            ListNode next = p.next;
            ListNode q = dummy;
            while (q.next != null && q.next.val < p.val) {
                q = q.next;
            }
            p.next = q.next;
            q.next = p;
            p = next;
        }
        return dummy.next;
    }
}
```





## 五、树

##### 5.1 [剑指 Offer 07. 重建二叉树](https://leetcode-cn.com/problems/zhong-jian-er-cha-shu-lcof/)

> 输入某二叉树的前序遍历和中序遍历的结果，请重建该二叉树。假设输入的前序遍历和中序遍历的结果中都不含重复的数字。

```Java
class Solution {
    private HashMap<Integer, Integer> hashMap = new HashMap<>();
    private int[] preorder;
    public TreeNode buildTree(int[] preorder, int[] inorder) {
        this.preorder = preorder;
        for (int i = 0; i < inorder.length; i++) {
            hashMap.put(inorder[i], i);
        }
        return build(0, 0, preorder.length - 1);
    }

    public TreeNode build(int r, int left, int right) {
        if (left > right) return null;
        TreeNode root = new TreeNode(preorder[r]);
        int i = hashMap.get(preorder[r]);
        root.left = build(r + 1, left, i - 1);
        root.right = build(r + i - left + 1, i + 1 , right);
        return root;
    }
}
```

##### 5.2 [104. 二叉树的最大深度](https://leetcode-cn.com/problems/maximum-depth-of-binary-tree/)

>给定一个二叉树，找出其最大深度。二叉树的深度为根节点到最远叶子节点的最长路径上的节点数。
**说明:** 叶子节点是指没有子节点的节点。

```Java
class Solution {
    public int maxDepth(TreeNode root) {
        if (root == null) return 0;
        int left = maxDepth(root.left);
        int right = maxDepth(root.right);
        return left > right? left + 1: right + 1;
    }
}
```

##### 5.2.1  [二叉树的直径](https://leetcode-cn.com/problems/diameter-of-binary-tree/)

>给定一棵二叉树，你需要计算它的直径长度。一棵二叉树的直径长度是任意两个结点路径长度中的最大值。这条路径可能穿过也可能不穿过根结点。

```java
class Solution {
    private int ans = 0;

    public int diameterOfBinaryTree(TreeNode root) {
        if (root == null) return 0;
        deepTree(root);
        return ans;
    }

    private int deepTree(TreeNode root) {
        if (root == null) return 0;
        int ldeep = deepTree(root.left);
        int rdeep = deepTree(root.right);
        ans = Math.max(ldeep + rdeep, ans);
        return Math.max(ldeep, rdeep) + 1; 
    }
}
```

##### 5.3 [98. 验证二叉搜索树](https://leetcode-cn.com/problems/validate-binary-search-tree/)

> 假设一个二叉搜索树具有如下特征：
>1. 节点的左子树只包含小于当前节点的数。
>2. 节点的右子树只包含大于当前节点的数。
>3. 所有左子树和右子树自身必须也是二叉搜索树。

```java
class Solution {
    public boolean isValidBST(TreeNode root) {
        return validBST(root, Long.MIN_VALUE, Long.MAX_VALUE);
    }

    private boolean validBST(TreeNode root, long low, long upper) {
        if (root == null) return true;
        if (root.val <= low || root.val >= upper) return false;
        return validBST(root.left, low, root.val) && validBST(root.right, root.val, upper);
    }
}
```

非递归算法：

```java
class Solution {
    public boolean isValidBST(TreeNode root) {
        Stack<TreeNode> stack = new Stack<TreeNode>();
        long inorder = Long.MIN_VALUE;
        while (!stack.isEmpty() || root != null) {
            while (root != null) {
                stack.push(root);
                root = root.left;
            }
            root = stack.pop();
            if (root.val <= inorder) {
                return false;
            }
            inorder = root.val;
            root = root.right;
        }
        return true;
    }
}
```

##### 5.4 [剑指 Offer 28. 对称的二叉树](https://leetcode-cn.com/problems/dui-cheng-de-er-cha-shu-lcof/)

```java
class Solution {
    public boolean isSymmetric(TreeNode root) {
        if (root == null) return true;
        return symmetric(root.left, root.right);
    }
    
    public boolean symmetric(TreeNode left, TreeNode right) {
        if (left == null && right == null) return true;
        if (left == null || right == null) return false;
        return (left.val == right.val) 
            && symmetric(left.left, right.right) 
            && symmetric(left.right, right.left);
    }
}
```

##### 5.5 [剑指 Offer 27. 二叉树的镜像](https://leetcode-cn.com/problems/er-cha-shu-de-jing-xiang-lcof/)

```java
class Solution {
    public TreeNode mirrorTree(TreeNode root) {
        if (root == null) return root;
        Queue<TreeNode> queue = new LinkedList<>();
        queue.offer(root);
        while (!queue.isEmpty()) {
            TreeNode node = queue.poll();
            TreeNode temp = node.left;
            node.left = node.right;
            node.right = temp;
            if (node.left != null) queue.offer(node.left);
            if (node.right != null) queue.offer(node.right);
        }
        return root;
    }
}
```

##### 5.6 [102. 二叉树的层序遍历](https://leetcode-cn.com/problems/binary-tree-level-order-traversal/)

```java
class Solution {
    public List<List<Integer>> levelOrder(TreeNode root) {
        List<List<Integer>> lists = new ArrayList<>();
        if (root == null) return lists;
        Queue<TreeNode> queue = new LinkedList<>();
        queue.add(root);
        while (queue.size() > 0) {
            int count = 0;
            List<Integer> list = new ArrayList<>();
            int size = queue.size();
            while(count++ < size) {
                TreeNode node = queue.poll();
                list.add(node.val);
                if (node.left != null) {
                    queue.add(node.left);
                }
                if (node.right != null) {
                    queue.add(node.right);
                }
            }
            lists.add(list);
        }
        return lists;
    }
}
```

##### 5.7 [剑指 Offer 32 - III. 从上到下打印二叉树 III](https://leetcode-cn.com/problems/cong-shang-dao-xia-da-yin-er-cha-shu-iii-lcof/)

> 请实现一个函数按照之字形顺序打印二叉树，即第一行按照从左到右的顺序打印，第二层按照从右到左的顺序打印，第三行再按照从左到右的顺序打印，其他行以此类推。

```java
class Solution {
    public List<List<Integer>> levelOrder(TreeNode root) {
        List<List<Integer>> ret = new ArrayList<>();
        Queue<TreeNode> queue = new LinkedList<>();
        if (root == null) return ret;
        queue.add(root);
        int direction = 1; // 左到右
        while (!queue.isEmpty()) {
            int size = queue.size();
            List<Integer> list = new ArrayList<>();
            for (int i = 0; i < size; i++) {
                TreeNode node = queue.poll();
                if (direction == 1) {
                    list.add(node.val);
                } else {
                    list.add(0, node.val);
                }
                if (node.left != null) queue.offer(node.left);
                if (node.right != null) queue.offer(node.right);
            }
            ret.add(list);
            if (direction == 1) direction = 2;
            else if (direction == 2) direction = 1;
        }
        return ret;
    }
}
```

##### 5.8 [剑指 Offer 54. 二叉搜索树的第k大节点] (https://leetcode-cn.com/problems/er-cha-sou-suo-shu-de-di-kda-jie-dian-lcof/)

>给定一棵二叉搜索树，请找出其中第k大的节点。

```java
class Solution {
    private int ans = 0, k = 0;

    public int kthLargest(TreeNode root, int k) {
        this.k = k;
        dfs(root);
        return ans;
    }

    public void dfs(TreeNode root) {
        if (root == null) return;
        dfs(root.right);
        if (k == 0) return;
        if (--k == 0) {
            ans = root.val;
            return;
        }
        dfs(root.left);
    }
}
```

##### 5.9 [剑指 Offer 55 - I. 二叉树的深度](https://leetcode-cn.com/problems/er-cha-shu-de-shen-du-lcof/)

>输入一棵二叉树的根节点，求该树的深度。从根节点到叶节点依次经过的节点（含根、叶节点）形成树的一条路径，最长路径的长度为树的深度。

```java
class Solution {
    public int maxDepth(TreeNode root) {
        if (root == null) return 0;
        int left = maxDepth(root.left);
        int right = maxDepth(root.right);
        return (left > right ? left:right) +1;
    }
}
```

**非递归**

```java
class Solution {
    public int maxDepth(TreeNode root) {
        if(root == null) return 0;
        List<TreeNode> queue = new LinkedList<>() {{ add(root); }}, tmp;
        int res = 0;
        while(!queue.isEmpty()) {
            tmp = new LinkedList<>();
            for(TreeNode node : queue) {
                if(node.left != null) tmp.add(node.left);
                if(node.right != null) tmp.add(node.right);
            }
            queue = tmp;
            res++;
        }
        return res;
    }
}
```


##### 5.10 [剑指 Offer 55 - II. 平衡二叉树](https://leetcode-cn.com/problems/ping-heng-er-cha-shu-lcof/)

>输入一棵二叉树的根节点，判断该树是不是平衡二叉树。如果某二叉树中任意节点的左右子树的深度相差不超过1，那么它就是一棵平衡二叉树。

```java
class Solution {
    public boolean isBalanced(TreeNode root) {
        if (root == null) return true;
        if (Math.abs(getTreeHeight(root.left) - getTreeHeight(root.right)) <= 1) {
            return isBalanced(root.left) && isBalanced(root.right);
        }
        return false;
    }

    public int getTreeHeight(TreeNode root) {
        if (root == null) return 0;
        int left = getTreeHeight(root.left);
        int right = getTreeHeight(root.right);
        return (left > right? left:right) + 1;
    }
}
```

##### 5.11 [剑指 Offer 68 - II. 二叉树的最近公共祖先]()

>最近公共祖先的定义为：“对于有根树 T 的两个结点 p、q，最近公共祖先表示为一个结点 x，满足 x 是 p、q 的祖先且 x 的深度尽可能大（一个节点也可以是它自己的祖先）。”

```java
class Solution {
    private TreeNode ancestor = null;
    public TreeNode lowestCommonAncestor(TreeNode root, TreeNode p, TreeNode q) {
        dfs(root, p, q);
        return ancestor;
    }

    public boolean dfs(TreeNode root, TreeNode p, TreeNode q) {
        if (root == null) return false;
        boolean lson = dfs(root.left, p, q);
        boolean rson = dfs(root.right, p, q);
        if ((lson && rson) || ((root == p || root == q) && (lson || rson))) {
            ancestor = root;
        }
        return lson || rson || root == p || root == q;
    }
}
```

##### 5.12 [剑指 Offer 68 - I. 二叉搜索树的最近公共祖先]()

**递归排序**
```java
class Solution {
    public TreeNode lowestCommonAncestor(TreeNode root, TreeNode p, TreeNode q) {
        TreeNode ancestor = root;
        while (true) {
          	// 注意循环体里面的用的是ancestor
            if (p.val < ancestor.val && q.val < ancestor.val) {
                ancestor = ancestor.left;
            } else if (p.val > ancestor.val && q.val > ancestor.val) {
                ancestor = ancestor.right;
            } else {
                break;
            }
        }
        return ancestor;
    }
}
```

**非递归**
```java
class Solution {
    public TreeNode lowestCommonAncestor(TreeNode root, TreeNode p, TreeNode q) {
        List<TreeNode> path_p = new ArrayList<>();
        List<TreeNode> path_q = new ArrayList<>();
        path_p = getPath(root, p);
        path_q = getPath(root, q);
        TreeNode target = null;
        for (int i = 0; i < path_p.size() && i < path_q.size(); i++) {
            if (path_p.get(i).val == path_q.get(i).val) {
                target = path_p.get(i);
            } else {
                break;
            }
        }
        return target;
    }

    public List<TreeNode> getPath(TreeNode root, TreeNode p) {
        List<TreeNode> ret = new ArrayList<>();
        ret.add(root);
        int target = p.val;
        while (root.val != target) {
            if (root == null) break;
            if (target < root.val) {
                ret.add(root.left);
                root = root.left;
            } else {
                ret.add(root.right);
                root = root.right;
            }
        }
        if (root.val == target) ret.add(root);
        return ret;
    }
}
```

##### 5.13 [剑指 Offer 26. 树的子结构](https://leetcode-cn.com/problems/shu-de-zi-jie-gou-lcof/)

>输入两棵二叉树A和B，判断B是不是A的子结构。(约定空树不是任意一个树的子结构)
>
>B是A的子结构， 即 A中有出现和B相同的结构和节点值。

**递归**

```java
class Solution {
    public boolean isSubStructure(TreeNode A, TreeNode B) {
        return (A != null && B != null) && (recur(A, B) || isSubStructure(A.left, B) || isSubStructure(A.right, B));
    }
    boolean recur(TreeNode A, TreeNode B) {
        if(B == null) return true;
        if(A == null || A.val != B.val) return false;
        return recur(A.left, B.left) && recur(A.right, B.right);
    }
}
```


**非递归**
```java
class Solution {
    public boolean isSubStructure(TreeNode A, TreeNode B) {
        if(B == null) return false;
        Queue<TreeNode> queue = new LinkedList<>();
        queue.offer(A);
        while(!queue.isEmpty()){
            TreeNode node = queue.poll();
            if(node.val == B.val){
                if(helper(node, B)){
                    return true;
                }
            }
            if(node.left != null){
                queue.offer(node.left);
            }
            if(node.right != null){
                queue.offer(node.right);
            }
        }
        return false;
    }

    private boolean helper(TreeNode nodeA, TreeNode nodeB){
        Queue<TreeNode> queueA = new LinkedList<>();
        Queue<TreeNode> queueB = new LinkedList<>();
        queueA.offer(nodeA);
        queueB.offer(nodeB);

        while(!queueB.isEmpty()){
            nodeA = queueA.poll();
            nodeB = queueB.poll();
            if(nodeA == null || nodeA.val != nodeB.val){
                return false;
            }
            if(nodeB.left != null){
                queueA.offer(nodeA.left);
                queueB.offer(nodeB.left);
            }
            if(nodeB.right != null){
                queueA.offer(nodeA.right);
                queueB.offer(nodeB.right);
            }
        }
        return true;
    }

}
```

[513. 找树左下角的值](https://leetcode.cn/problems/find-bottom-left-tree-value/)

>给定一个二叉树的 **根节点** `root`，请找出该二叉树的 **最底层 最左边** 节点的值。
>
>假设二叉树中至少有一个节点。
>
> 
>
>**示例 1:**
>
>![img](https://assets.leetcode.com/uploads/2020/12/14/tree1.jpg)
>
>```
>输入: root = [2,1,3]
>输出: 1
>```
>
>

```
class Solution {
    public int findBottomLeftValue(TreeNode root) {
        int ret = 0;
        Queue<TreeNode> queue = new ArrayDeque<TreeNode>();
        queue.offer(root);
        while (!queue.isEmpty()) {
            TreeNode p = queue.poll();
            // 这里先右子树入队、
            if (p.right != null) {
                queue.offer(p.right);
            }
            if (p.left != null) {
                queue.offer(p.left);
            }
            ret = p.val;
        }
        return ret;
    }
}
```



## 六、排序与搜索

#####  6.1 快速排序

```java
public class QuickSort {    
	public static void quickSort(int[] nums, int l, int r) {
        if (l < r) {
            int position = partition(nums, l, r);
            quickSort(nums, l, position - 1);
            quickSort(nums, position + 1, r);
        }
    }

    public static int partition(int[] nums, int left, int right) {
        int target = nums[left];
        while (left < right) {
            while (left < right && nums[right] >= target) right--;
            nums[left] = nums[right];
            while (left < right && nums[left] <= target) left++;
            nums[right] = nums[left];
        }
        nums[left] = target;
        return left;
    }
    
    // 非递归实现快排
    public static void quickSort2(int[] nums) {
        Stack<Integer> stack = new Stack<>();
        stack.add(0);
        stack.add(nums.length - 1);
        while (!stack.isEmpty()) {
            int right = stack.pop();
            int left = stack.pop();
            int parti_pos = partition(nums, left, right);
            if (left < parti_pos) {
                stack.add(left);
                stack.add(parti_pos - 1);
            }
            if ((parti_pos + 1) < right) {
                stack.add(parti_pos + 1);
                stack.add(right);
            }
        }
    }    
}
```

#####  6.2 归并排序

```java
public class MergeSort {  
	// 归并排序
    public static void mergeSort(int[] nums, int left, int right) {
        if (left < right) {
            int mid = (left + right) / 2;
            mergeSort(nums, left, mid);
            mergeSort(nums, mid + 1, right);
            merge(nums, left, mid, right);
        }
    }

    public static void merge(int[] nums, int left, int mid, int right) {
        int[] temp = new int[nums.length];
        int i = left, j = mid + 1, k = 0;
        while (i <= mid && j <= right) {
            if (nums[i] <= nums[j]) {
                temp[k++] = nums[i++];
            } else {
                temp[k++] = nums[j++];
            }
        }
        while (i <= mid) temp[k++] = nums[i++];
        while (j <= right) temp[k++] = nums[j++];
        k = 0;
        while (left <= right) {
            nums[left++] = temp[k++];
        }
    }
}
```

#####  6.3 堆排序

```java
public class HeapSort {
    // 堆排序
    public static void heapSort(int[] nums) {
        for (int i = nums.length / 2 - 1; i >= 0; i--) {
            adjustHeap(nums, i, nums.length - 1);
        }

        for (int t = nums.length - 1; t >= 0; t--) {
            swap(nums, 0, t);
            adjustHeap(nums, 0, t);
        }
    }

    // 建立一个最大堆（parent >= left && parent >= right）
    public static void adjustHeap(int[] nums, int i, int len) {
        int target = i;
        int left = 2 * i + 1;
        int right = 2 * i + 2;
        if (left < len && nums[left] > nums[i]) target = left;
        if (right < len && nums[right] > nums[target]) target = right;
        if (target != i) {
            swap(nums, i, target);
            adjustHeap(nums, target, len);
        }
    }
}
```


## 七、回溯算法

##### 7.1 [17. 电话号码的字母组合](https://leetcode.cn/problems/letter-combinations-of-a-phone-number/description/)

>给定一个仅包含数字 2-9 的字符串，返回所有它能表示的字母组合。答案可以按 任意顺序 返回。
>给出数字到字母的映射如下（与电话按键相同）。注意 1 不对应任何字母。
![](https://assets.leetcode-cn.com/aliyun-lc-upload/uploads/2021/11/09/200px-telephone-keypad2svg.png)

```java
class Solution {
    Map<Character, String> phoneMap = new HashMap<Character, String>() {{
        put('2', "abc");
        put('3', "def");
        put('4', "ghi");
        put('5', "jkl");
        put('6', "mno");
        put('7', "pqrs");
        put('8', "tuv");
        put('9', "wxyz");
    }};

    public List<String> letterCombinations(String digits) {
        List<String> ans = new ArrayList<>();
        if (digits == null || digits.length() == 0) {
            return ans;
        }
        
        backtrace(digits, 0, "", ans);
        return ans;
    }

    private void backtrace(String digits, int begin, String string, List<String> ans) {
        if (begin == digits.length()) {
            ans.add(string);
            return;
        }

        Character character = digits.charAt(begin);
        String str = phoneMap.get(character);
        for (int i = 0; i < str.length(); i++) {
            string += str.charAt(i);
            backtrace(digits, begin + 1, string, ans);
            string = string.substring(0, string.length() - 1);
        }
    }
}
```

##### 7.2 [39. 组合总和](https://leetcode.cn/problems/combination-sum/description/)

>给你一个 无重复元素 的整数数组 candidates 和一个目标整数 target ，找出 candidates 中可以使数字和为目标数 target 的 所有 不同组合 ，并以列表形式返回。你可以按 任意顺序 返回这些组合。

>candidates 中的 同一个 数字可以 无限制重复被选取 。如果至少一个数字的被选数量不同，则两种组合是不同的。 

>对于给定的输入，保证和为 target 的不同组合数少于 150 个。
>
>输入：candidates = [2,3,6,7], target = 7
>输出：[[2,2,3],[7]]
>解释：
>2 和 3 可以形成一组候选，2 + 2 + 3 = 7 。注意 2 可以使用多次。
>7 也是一个候选， 7 = 7 。
>仅有这两种组合。
>

```java
class Solution {
    public List<List<Integer>> combinationSum(int[] candidates, int target) {
        List<List<Integer>> list = new ArrayList<>();
        List<Integer> ans = new ArrayList<>();
        backtrack(candidates, 0, target, ans, list);
        return list;
    }

    private void backtrack(int[] candidates, int begin, int target, List<Integer> ans, List<List<Integer>> list) {
        if (target < 0) {
            return;
        }

        if (target == 0) {
            list.add(new ArrayList<>(ans));
            return;
        }

        for (int i = begin; i < candidates.length; i++) {
            ans.add(candidates[i]);
            backtrack(candidates, i, target - candidates[i], ans, list);
            ans.remove(ans.size() - 1);
        }
    }
}
```


##### 7.1 [剑指 Offer 38. 字符串的排列](https://leetcode-cn.com/problems/zi-fu-chuan-de-pai-lie-lcof/)

> 输入一个字符串，打印出该字符串中字符的所有排列。

```Java
class Solution {
    boolean[] visit;
    public List<List<Integer>> permute(int[] nums) {
        List<List<Integer>> list = new ArrayList<>();
        List<Integer> ans = new ArrayList<>();
        visit = new boolean[nums.length];
        dfs(nums, 0, ans, list);
        return list;
    }

    private void dfs(int[] nums, int indx, List<Integer> ans, List<List<Integer>> list) {
        if (indx == nums.length) {
            list.add(new ArrayList<>(ans));
            return;
        }

        for (int i = 0; i < nums.length; i++) {
            if (!visit[i]) {
                visit[i] = true;
                ans.add(nums[i]);
                dfs(nums, indx + 1, ans, list);
                visit[i] = false;
                ans.remove(indx);
            }
        }
    }
}
```



##### 7.2 [全排列 II](https://leetcode.cn/problems/permutations-ii/description/)

>>给定一个可包含重复数字的序列 nums ，按任意顺序 返回所有不重复的全排列。
>
>输入：nums = [1,1,2]
>输出：
>[[1,1,2],
> [1,2,1],
> [2,1,1]]

```java
class Solution {
    boolean[] visit;
    public List<List<Integer>> permuteUnique(int[] nums) {
        List<List<Integer>> list = new ArrayList<>();
        List<Integer> ans = new ArrayList<>();
        visit = new boolean[nums.length];
        Arrays.sort(nums);
        dfs(nums, 0, ans, list);
        return list;
    }

    private void dfs(int[] nums, int indx, List<Integer> ans, List<List<Integer>> list) {
        if (indx == nums.length) {
            list.add(new ArrayList<>(ans));
            return;
        }

        for (int i = 0; i < nums.length; i++) {
            if (visit[i]) {
                continue;
            }

            if (i > 0 && nums[i] == nums[i - 1] && !visit[i-1]) {
                continue;
            }

            visit[i] = true;
            ans.add(nums[i]);
            dfs(nums, indx + 1, ans, list);
            visit[i] = false;                
            ans.remove(indx);
        }
    }
}
```


##### 7.3 [77. 组合](https://leetcode.cn/problems/combinations/description/)

>给定两个整数 n 和 k，返回范围 [1, n] 中所有可能的 k 个数的组合。
>
>你可以按 任何顺序 返回答案。
>
>示例 1：
>
>输入：n = 4, k = 2
>输出：
>[
>  [2,4],
>  [3,4],
>  [2,3],
>  [1,2],
>  [1,3],
>  [1,4],
>]
>

```java
class Solution {

    List<List<Integer>> list = new ArrayList<>();
    List<Integer> ans = new ArrayList<>();
    boolean[] visit;

    public List<List<Integer>> combine(int n, int k) {
        visit = new boolean[n + 1];
        backtrace(n, k, 1);
        return list;
    }

    private void backtrace(int n, int k, int startIndex) {
        if (ans.size() == k) {
            list.add(new ArrayList<>(ans));
            return;
        }

        for (int i = startIndex; i <= n; i++) {
            if (!visit[i]) {
                visit[i] = true;
                ans.add(i);
                backtrace(n, k, i + 1);
                visit[i] = false;
                ans.remove(ans.size() - 1);
            }
        }
    }
}
```



##### 7.2 [面试题34. 二叉树中和为某一值的路径](https://leetcode-cn.com/problems/er-cha-shu-zhong-he-wei-mou-yi-zhi-de-lu-jing-lcof/)

> 输入一棵二叉树和一个整数，打印出二叉树中节点值的和为输入整数的所有路径。从树的根节点开始往下一直到叶节点所经过的节点形成一条路径。

```Java
class Solution {
    public List<List<Integer>> pathSum(TreeNode root, int sum) {
        List<List<Integer>> rets = new ArrayList<>();
        List<Integer> ret = new ArrayList<>();
        dfsPathSum(root, sum, ret, rets);
        return rets;
    }

    public void dfsPathSum(TreeNode root, int target, List<Integer> ret, List<List<Integer>> rets) {
        if (root == null) {
            return;
        }
        target = target - root.val;
        ret.add(root.val);
        if (target == 0 && root.left == null && root.right == null) {
            rets.add(new ArrayList<>(ret));
        }
        if (root.left != null) {
            dfsPathSum(root.left, target, ret, rets);
        }
        if (root.right != null) {
            dfsPathSum(root.right, target, ret, rets);
        }
        ret.remove(ret.size() - 1);
    }
}
```



[78. 子集](https://leetcode.cn/problems/subsets/)

>给你一个整数数组 `nums` ，数组中的元素 **互不相同** 。返回该数组所有可能的子集（幂集）。
>
>解集 **不能** 包含重复的子集。你可以按 **任意顺序** 返回解集。
>
> 
>
>**示例 1：**
>
>```
>输入：nums = [1,2,3]
>输出：[[],[1],[2],[1,2],[3],[1,3],[2,3],[1,2,3]]
>```
>
>**示例 2：**
>
>```
>输入：nums = [0]
>输出：[[],[0]]
>```
>
> 
>
>**提示：**
>
>- `1 <= nums.length <= 10`
>- `-10 <= nums[i] <= 10`
>- `nums` 中的所有元素 **互不相同**
>
>



```
class Solution {
    List<Integer> t = new ArrayList<Integer>();
    List<List<Integer>> ans = new ArrayList<List<Integer>>();

    public List<List<Integer>> subsets(int[] nums) {
        dfs(0, nums);
        return ans;
    }

    public void dfs(int cur, int[] nums) {
        if (cur == nums.length) {
            ans.add(new ArrayList<Integer>(t));
            return;
        }
        t.add(nums[cur]);
        dfs(cur + 1, nums);
        t.remove(t.size() - 1);
        dfs(cur + 1, nums);
    }
}
```



##### 7.3 [N 皇后](https://leetcode-cn.com/problems/n-queens/)

> n 皇后问题 研究的是如何将 n 个皇后放置在 n×n 的棋盘上，并且使皇后彼此之间不能相互攻击。
> 给你一个整数 n ，返回所有不同的 n 皇后问题 的解决方案。
> 每一种解法包含一个不同的 n 皇后问题 的棋子放置方案，该方案中 'Q' 和 '.' 分别代表了皇后和空位。

示例 1：
![](https://assets.leetcode.com/uploads/2020/11/13/queens.jpg)
输入：n = 4
输出：[[".Q..","...Q","Q...","..Q."],["..Q.","Q...","...Q",".Q.."]]
解释：如上图所示，4 皇后问题存在两个不同的解法。

```Java
class Solution {
    private List<List<String>> ret = new ArrayList<>();

    public List<List<String>> solveNQueens(int n) {
        char[][] board = new char[n][n];
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++) {
                board[i][j] = '.';
            }
        int row = 0;
        dfs(board, row, n);
        return ret;
    }

    public void dfs(char[][] board, int row, int n) {
        if (row == n) {
            ret.add(transform(board, n));
            return;
        }
        for (int i = 0; i < n; i++) {
            if (isSafePosition(board, n, row, i)) {
                board[row][i] = 'Q';
                dfs(board, row + 1, n);
                board[row][i] = '.';
            }
        }
    }

    public boolean isSafePosition(char[][] board, int n, int row, int col) {
        // 同一行
        for (int c = 0; c < col; c++) {
            if (board[row][c] == 'Q') return false;
        }
        // 同一列
        for (int r = 0; r < row; r++) {
            if (board[r][col] == 'Q') return false;
        }
        // 对角线
        for (int i = row - 1, j = col - 1; i >= 0 && j >= 0; i--, j--) {
            if (board[i][j] == 'Q') return false;
        }

        for (int i = row - 1, j = col + 1; i >= 0 && j < n; i--, j++) {
            if (board[i][j] == 'Q') return false;
        }
        return true;
    }

    public List<String> transform(char[][] board, int n) {
        List<String> list = new ArrayList<>();
        for (int i = 0; i < n; i++) {
            StringBuilder stringBuilder = new StringBuilder();
            for (int j = 0; j < n; j++) {
                stringBuilder.append(board[i][j]);
            }
            list.add(stringBuilder.toString());
        }
        return list;
    }
}
```

##### 7.4 [22. 括号生成](https://leetcode-cn.com/problems/generate-parentheses/)

> 数字 `n` 代表生成括号的对数，请你设计一个函数，用于能够生成所有可能的并且 **有效的** 括号组合。
>
> ```
> 输入：n = 3
> 输出：["((()))","(()())","(())()","()(())","()()()"]
> ```

```java
class Solution {
    public List<String> generateParenthesis(int n) {
        List<String> ret = new ArrayList<>();
        StringBuilder stringBuilder = new StringBuilder();
        dfsx(n, 0, 0, stringBuilder, ret);
        return ret;
    }

    public void dfsx(int n, int open, int close, StringBuilder string, List<String> ret) {
        if (string.length() == n * 2) {
            ret.add(string.toString());
            return;
        }

        if (open < n) {
            string.append("(");
            dfsx(n, open + 1, close, string, ret);
            string.deleteCharAt(string.length()-1);
        }
        // 注意这里
        if (close < open) {
            string.append(")");
            dfsx(n, open, close + 1, string, ret);
            string.deleteCharAt(string.length()-1);
        }
    }
}
```

##### 7.10 [567. 字符串的排列](https://leetcode.cn/problems/permutation-in-string/)

>给你两个字符串 s1 和 s2 ，写一个函数来判断 s2 是否包含 s1 的排列。如果是，返回 true ；否则，返回 false 。

>换句话说，s1 的排列之一是 s2 的 子串 。

>示例 1：

>输入：s1 = "ab" s2 = "eidbaooo"
>输出：true
>解释：s2 包含 s1 的排列之一 ("ba").
>示例 2：

>输入：s1= "ab" s2 = "eidboaoo"
>输出：false

```java
class Solution {
    public boolean checkInclusion(String s1, String s2) {
        int m = s1.length();
        int n = s2.length();
        if (m > n) {
            return false;
        }
        int[] array1 = new int[26];
        int[] array2 = new int[26];
        for (int i = 0; i < m; i++) {
            ++array1[s1.charAt(i) - 'a'];
            ++array2[s2.charAt(i) - 'a'];
        }

        if (Arrays.equals(array1, array2)) {
            return true;
        }

        for (int j = m; j < n; j++) {
            ++array2[s2.charAt(j) - 'a'];
            --array2[s2.charAt(j - m) - 'a'];
            if (Arrays.equals(array1, array2)) {
                return true;
            }
        }
        return false;
    }
}
```



[78. 子集](https://leetcode.cn/problems/subsets/)

>给你一个整数数组 `nums` ，数组中的元素 **互不相同** 。返回该数组所有可能的子集（幂集）。
>
>解集 **不能** 包含重复的子集。你可以按 **任意顺序** 返回解集。
>
> 
>
>**示例 1：**
>
>```
>输入：nums = [1,2,3]
>输出：[[],[1],[2],[1,2],[3],[1,3],[2,3],[1,2,3]]
>```
>
>**示例 2：**
>
>```
>输入：nums = [0]
>输出：[[],[0]]
>```
>
>



>class Solution {
>
>​    List<Integer> t = new ArrayList<Integer>();
>
>​    List<List<Integer>> ans = new ArrayList<List<Integer>>();
>
>​    public List<List<Integer>> subsets(int[] nums) {
>
>​        dfs(0, nums);
>
>​        return ans;
>
>​    }
>
>​    public void dfs(int cur, int[] nums) {
>
>​        if (cur == nums.length) {
>
>​            ans.add(new ArrayList<Integer>(t));
>
>​            return;
>
>​        }
>
>​        t.add(nums[cur]);
>
>​        dfs(cur + 1, nums);
>
>​        t.remove(t.size() - 1);
>
>​        dfs(cur + 1, nums);
>
>   }
>
>}



## 八、动态规划

##### 8.1 [剑指 Offer 10- I. 斐波那契数列](https://leetcode-cn.com/problems/fei-bo-na-qi-shu-lie-lcof/)

写一个函数，输入 `n` ，求斐波那契（Fibonacci）数列的第 `n` 项（即 `F(N)`）。斐波那契数列的定义如下：
```
F(0) = 0,   F(1) = 1
F(N) = F(N - 1) + F(N - 2), 其中 N > 1.
```
斐波那契数列由 0 和 1 开始，之后的斐波那契数就是由之前的两数相加而得出。

```Java
class Solution {
    public int fib(int n) {
        int a = 0, b = 1, sum = 0;
        for (int i = 0; i < n; i++) {
            sum = (a+b) % 1000000007;
            a = b;
            b = sum;
        }
        return a;        
    }
}
```

##### 8.2 [剑指 Offer 10- II. 青蛙跳台阶问题](https://leetcode-cn.com/problems/qing-wa-tiao-tai-jie-wen-ti-lcof/)

>一只青蛙一次可以跳上1级台阶，也可以跳上2级台阶。求该青蛙跳上一个 n 级的台阶总共有多少种跳法。

答案需要取模 1e9+7（1000000007），如计算初始结果为：1000000008，请返回 1。

```Java
class Solution {
    public int numWays(int n) {
        if (n == 0) return 1;
        if (n == 1) return 1;
        if (n == 2) return 2;
        int a = 1, b = 2,sum = 0;
        for (int i = 0; i < n - 2; i++) {
            sum = (a+b) % 1000000007;
            a = b;
            b = sum;
        }
        return b;
    }
}
```

##### 8.3 [剑指 Offer 42. 连续子数组的最大和](https://leetcode-cn.com/problems/lian-xu-zi-shu-zu-de-zui-da-he-lcof/)

> 输入一个整型数组，数组中的一个或连续多个整数组成一个子数组。求所有子数组的和的最大值。

```Java
class Solution {
    public int maxSubArray(int[] nums) {
        int[] dp = new int[nums.length];
        dp[0] = nums[0];
        int max = dp[0];
        for (int i = 1; i < nums.length; i++) {
          	if（dp[i-1] > 0）{
              
            } else {
              
            }
            dp[i] = Math.max(nums[i], dp[i-1] + nums[i]);
            max = Math.max(max, dp[i]);
        }
        return max;
    }
}
```

##### 8.4 [打家劫舍](https://leetcode-cn.com/leetbook/read/top-interview-questions-easy/xnq4km/)

>你是一个专业的小偷，计划偷窃沿街的房屋。每间房内都藏有一定的现金，影响你偷窃的唯一制约因素就是相邻的房屋装有相互连通的防盗系统，如果两间相邻的房屋在同一晚上被小偷闯入，系统会自动报警。
>
>给定一个代表每个房屋存放金额的非负整数数组，计算你不触动警报装置的情况下 ，一夜之内能够偷窃到的最高金额。
>
>输入：[1,2,3,1]
>输出：4
>解释：偷窃 1 号房屋 (金额 = 1) ，然后偷窃 3 号房屋 (金额 = 3)。
>     偷窃到的最高金额 = 1 + 3 = 4 。

```Java
class Solution {
    public int rob(int[] nums) {
        if (nums.length == 0) return 0;
        if (nums.length == 1) return nums[0];
        int[] dp = new int[nums.length];
        dp[0] = nums[0];
        dp[1] = Math.max(nums[1], nums[0]);
        for (int i = 2; i < nums.length; i++) {
            dp[i] = Math.max(dp[i - 1], dp[i - 2] + nums[i]);
        }
        int max = dp[0];
        for (int m = 0; m < dp.length; m++) {
            if (dp[m] > max) max = dp[m];
        }
        return max;
    }
}
```

##### 8.5 [322. 零钱兑换](https://leetcode-cn.com/problems/coin-change/)

> 给定不同面额的硬币 coins 和一个总金额 amount。编写一个函数来计算可以凑成总金额所需的最少的硬币个数。如果没有任何一种硬币组合能组成总金额，返回 -1。
>
> 你可以认为每种硬币的数量是无限的。
>

```java
public class Solution {
    public int coinChange(int[] coins, int amount) {
        int max = amount + 1;
        int[] dp = new int[amount + 1];
        Arrays.fill(dp, max);
        dp[0] = 0;
        for (int i = 1; i <= amount; i++) {
            for (int j = 0; j < coins.length; j++) {
                if (coins[j] <= i) {
                    dp[i] = Math.min(dp[i], dp[i - coins[j]] + 1);
                }
            }
        }
        return dp[amount] > amount ? -1 : dp[amount];
    }
}
```

##### 8.6 300. 最长递增子序列

> 给你一个整数数组 nums ，找到其中最长严格递增子序列的长度。
>
> 子序列是由数组派生而来的序列，删除（或不删除）数组中的元素而不改变其余元素的顺序。例如，[3,6,2,7] 是数组 [0,3,1,6,2,2,7] 的子序列。

```java
class Solution {
    public int lengthOfLIS(int[] nums) {
        int length = nums.length;
        int[] dp = new int[length];
        int ret = 1;
        Arrays.fill(dp, 1);
        for (int i = 1; i < length; i++) {
            for(int j = 0; j < i; j++) {
                if (nums[j] < nums[i]) {
                    dp[i] = Math.max(dp[i], 1 + dp[j]);
                }
            }
            ret = Math.max(ret, dp[i]);
        }
        return ret;
    }
}
```

##### 8.7 [279. 完全平方数](https://leetcode-cn.com/problems/perfect-squares/)

> 给定正整数 n，找到若干个完全平方数（比如 1, 4, 9, 16, ...）使得它们的和等于 n。你需要让组成和的完全平方数的个数最少。
>
> 给你一个整数 n ，返回和为 n 的完全平方数的 最少数量 。
>

```java
class Solution {
    public int numSquares(int n) {
        int[] dp = new int[n + 1]; // 默认初始化值都为0
        for (int i = 1; i <= n; i++) {
            dp[i] = i; // 最坏的情况就是每次+1
            for (int j = 1; i - j * j >= 0; j++) { 
                dp[i] = Math.min(dp[i], dp[i - j * j] + 1); // 动态转移方程
            }
        }
        return dp[n];
    }
}
```

##### 8.8 [887. 鸡蛋掉落](https://leetcode.cn/problems/super-egg-drop/description/)

>给你 k 枚相同的鸡蛋，并可以使用一栋从第 1 层到第 n 层共有 n 层楼的建筑。
>
>已知存在楼层 f ，满足 0 <= f <= n ，任何从 高于 f 的楼层落下的鸡蛋都会碎，从 f 楼层或比它低的楼层落下的鸡蛋都不会破。

>每次操作，你可以取一枚没有碎的鸡蛋并把它从任一楼层 x 扔下（满足 1 <= x <= n）。如果鸡蛋碎了，你就不能再次使用它。如果某枚鸡蛋扔下后没有摔碎，则可以在之后的操作中 重复使用 这枚鸡蛋。

>请你计算并返回要确定 f 确切的值 的 最小操作次数 是多少？


>示例 1：

>输入：k = 1, n = 2
>输出：2
>解释：
>鸡蛋从 1 楼掉落。如果它碎了，肯定能得出 f = 0 。 
>否则，鸡蛋从 2 楼掉落。如果它碎了，肯定能得出 f = 1 。 
>如果它没碎，那么肯定能得出 f = 2 。 
>因此，在最坏的情况下我们需要移动 2 次以确定 f 是多少。 
>

```java
class Solution {
    public int twoEggDrop(int n) {
        int k = 2;
        int[][] dp = new int[k + 1][n + 1];
        for (int i = 0; i <= n; i++) dp[1][i] = i;
        for (int i=1;i<=n;i++) {
            for (int j=2;j<=k;j++) {
                int ans = Integer.MAX_VALUE;
                // i层楼j个鸡蛋，从m楼尝试drop
                for (int m = 1; m <= i; m++) {
                    ans = Math.min(ans, Math.max(dp[j - 1][m - 1], dp[j][i - m]) + 1);
                }
                dp[j][i] = ans;
            }
        }
        return dp[k][n];
    }
}
```









## 九、贪心算法

##### 9.1 [55. 跳跃游戏](https://leetcode-cn.com/problems/jump-game/)

> 给定一个非负整数数组 nums ，你最初位于数组的 第一个下标 。数组中的每个元素代表你在该位置可以跳跃的最大长度。判断你是否能够到达最后一个下标。
> 示例 1：
> 输入：nums = [2,3,1,1,4]
> 输出：true
> 解释：可以先跳 1 步，从下标 0 到达下标 1, 然后再从下标 1 跳 3 步到达最后一个下标。

![](https://assets.leetcode-cn.com/solution-static/45/45_fig1.png)

```java
class Solution {
    public boolean canJump(int[] nums) {
        int length = nums.length;
        int rightMost = 0;
        for (int i = 0; i < length; i++) {
            if (i > rightMost) {
                return false;
            }
            rightMost = Math.max(rightMost, i + nums[i]);
            if (rightMost >= length - 1) {
                return true;
            }
        }
        return false;
    }
}
```

##### 9.2 [45. 跳跃游戏 II](https://leetcode.cn/problems/jump-game-ii/description/)

>给定一个长度为 n 的 0 索引整数数组 nums。初始位置为 nums[0]。

>每个元素 nums[i] 表示从索引 i 向前跳转的最大长度。换句话说，如果你在 nums[i] 处，你可以跳转到任意 nums[i + j] 处:

>0 <= j <= nums[i] 
>i + j < n
>返回到达 nums[n - 1] 的最小跳跃次数。生成的测试用例可以到达 nums[n - 1]。


>示例 1:
>
>输入: nums = [2,3,1,1,4]
>输出: 2
>解释: 跳到最后一个位置的最小跳跃数是 2。
>     从下标为 0 跳到下标为 1 的位置，跳 1 步，然后跳 3 步到达数组的最后一个位置。

```java
class Solution {
    public int jump(int[] nums) {
        int ans = 0;
        int end = 0;
        int length = nums.length;
        int maxRight = 0;
        for (int i = 0; i < length - 1; i++) {
            maxRight = Math.max(maxRight, i + nums[i]);
            if (i == end) {
                end = maxRight;
                ans += 1;
            }
        }

        return ans;
    }
}
```

##### 9.3 []()

>
>
>
>
>

```java

```


## 十、位运算

##### 10.1 [剑指 Offer 15. 二进制中1的个数](https://leetcode-cn.com/problems/er-jin-zhi-zhong-1de-ge-shu-lcof/)

> 请实现一个函数，输入一个整数（以二进制串形式），输出该数二进制表示中 1 的个数。例如，把 9 表示成二进制是 1001，有 2 位是 1。因此，如果输入 9，则该函数输出 2。
>

```Java
public class Solution {
    public int hammingWeight(int n) {
        int ret = 0;
        while(n != 0) {
            n = n & (n - 1);
            ret ++;
        }
        return ret;
    }
}
```

##### 10.2 [只出现一次的数字](https://leetcode-cn.com/problems/single-number/)

> 给定一个非空整数数组，除了某个元素只出现一次以外，其余每个元素均出现两次。找出那个只出现了一次的元素。

```Java
class Solution {
    public int singleNumber(int[] nums) {
        int ret = 0;
        for (int i = 0; i < nums.length; i++) {
            ret ^= nums[i];
        }
        return ret;
    }
}
```

##### 10.3 [剑指 Offer 56 - I. 数组中数字出现的次数](https://leetcode-cn.com/problems/shu-zu-zhong-shu-zi-chu-xian-de-ci-shu-lcof/)

>一个整型数组 nums 里除两个数字之外，其他数字都出现了两次。请写程序找出这两个只出现一次的数字。要求时间复杂度是O(n)，空间复杂度是O(1)。

```java
class Solution {
    public int[] singleNumbers(int[] nums) {
        int temp = 0;
        for (int i = 0; i < nums.length; i++) {
            temp ^= nums[i];
        }
        int h = 1;
        while((h & temp) == 0) {
            h = h << 1;
        }
        int a = 0;
        int b = 0;
        for (int j = 0; j < nums.length; j++) {
            if((h & nums[j]) != 0) {
                a = a ^nums[j];
            } else {
                b = b ^ nums[j];
            }
        }
        return new int[]{a, b};
    }
}
```

##### 10.4 [剑指 Offer 56 - II. 数组中数字出现的次数 II](https://leetcode-cn.com/problems/shu-zu-zhong-shu-zi-chu-xian-de-ci-shu-ii-lcof/)

>在一个数组 nums 中除一个数字只出现一次之外，其他数字都出现了三次。请找出那个只出现一次的数字。

```java
class Solution {
    public int singleNumber(int[] nums) {
        int ones = 0, twos = 0;
        for(int num : nums){
            ones = ones ^ num & ~twos;
            twos = twos ^ num & ~ones;
        }
        return ones;
    }
}
```

## 十一、其他

##### 11.1 [146. LRU 缓存机制](https://leetcode-cn.com/problems/lru-cache/)

> 实现 LRUCache 类：
>
> LRUCache(int capacity) 以正整数作为容量 capacity 初始化 LRU 缓存
> int get(int key) 如果关键字 key 存在于缓存中，则返回关键字的值，否则返回 -1 。
> void put(int key, int value) 如果关键字已经存在，则变更其数据值；如果关键字不存在，则插入该组「关键字-值」。当缓存容量达到上限时，它应该在写入新数据之前删除最久未使用的数据值，从而为新的数据值留出空间。

```java
public class LRUCache {
    class DLinkedNode {
        int key;
        int value;
        DLinkedNode prev;
        DLinkedNode next;
        public DLinkedNode() {}
        public DLinkedNode(int _key, int _value) {key = _key; value = _value;}
    }

    private Map<Integer, DLinkedNode> cache = new HashMap<Integer, DLinkedNode>();
    private int size;
    private int capacity;
    private DLinkedNode head, tail;

    public LRUCache(int capacity) {
        this.size = 0;
        this.capacity = capacity;
        // 使用伪头部和伪尾部节点
        head = new DLinkedNode();
        tail = new DLinkedNode();
        head.next = tail;
        tail.prev = head;
    }

    public int get(int key) {
        DLinkedNode node = cache.get(key);
        if (node == null) {
            return -1;
        }
        // 如果 key 存在，先通过哈希表定位，再移到头部
        moveToHead(node);
        return node.value;
    }

    public void put(int key, int value) {
        DLinkedNode node = cache.get(key);
        if (node == null) {
            // 如果 key 不存在，创建一个新的节点
            DLinkedNode newNode = new DLinkedNode(key, value);
            // 添加进哈希表
            cache.put(key, newNode);
            // 添加至双向链表的头部
            addToHead(newNode);
            ++size;
            if (size > capacity) {
                // 如果超出容量，删除双向链表的尾部节点
                DLinkedNode tail = removeTail();
                // 删除哈希表中对应的项
                cache.remove(tail.key);
                --size;
            }
        }
        else {
            // 如果 key 存在，先通过哈希表定位，再修改 value，并移到头部
            node.value = value;
            moveToHead(node);
        }
    }

    private void addToHead(DLinkedNode node) {
        node.prev = head;
        node.next = head.next;
        head.next.prev = node;
        head.next = node;
    }

    private void removeNode(DLinkedNode node) {
        node.prev.next = node.next;
        node.next.prev = node.prev;
    }

    private void moveToHead(DLinkedNode node) {
        removeNode(node);
        addToHead(node);
    }

    private DLinkedNode removeTail() {
        DLinkedNode res = tail.prev;
        removeNode(res);
        return res;
    }
}
```
