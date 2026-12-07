#include <iostream>
#include <string>
#include <vector>

int main()
{
    std::cout << "C++ 环境可用。\n";
    std::cout << "__cplusplus = " << __cplusplus << "（201703 表示 C++17）\n";

    std::vector<std::string> names{"甲", "乙", "丙"};
    int total = 0;
    for (const std::string &name : names) {
        // 这一行按 F9 打断点，F5 启动调试，可在左侧看到 name 和 total
        std::cout << "第 " << total + 1 << " 个：" << name << "\n";
        total += 1;
    }
    std::cout << "共 " << total << " 个。\n";
    return 0;
}
