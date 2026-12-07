#include <stdio.h>
#include <stdlib.h>

int count_words(const char *text)
{
    int count = 0;
    int in_word = 0;
    for (const char *p = text; *p; p++) {
        if (*p == ' ') {
            in_word = 0;
        } else if (!in_word) {
            in_word = 1;
            count++;
        }
    }
    return count;
}

int main(void)
{
    const char *sentence = "hello c world";
    int n = count_words(sentence);
    /* 在这一行按 F9 打断点，F5 启动调试，可在左侧看到 sentence 和 n */
    printf("单词数：%d\n", n);
    return 0;
}
