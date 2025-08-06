#!/bin/bash
#!/bin/bash
echo "=============================================="
echo "          和美缘 婚恋网 - 启动菜单"
echo "=============================================="
echo "检测到可能的运行问题，已更新启动程序"
echo "=============================================="
echo "请选择操作:"
echo "1. 快速启动 (推荐)"
echo "2. 高级选项 (开发/构建)"
echo "3. 离线运行模式 (无需网络)"
echo "4. 生成网页部署文件 (用于上传到网站服务器)"
echo "=============================================="
read -p "请输入选项 (1/2/3): " choice

# 检查Node.js是否安装
if ! command -v node &> /dev/null; then
    echo "=============================================="
    echo "错误：未检测到Node.js环境"
    echo "请先安装Node.js: https://nodejs.org/"
    echo "=============================================="
    exit 1
fi

# 检查包管理器
PKG_MANAGER="pnpm"
if ! command -v pnpm &> /dev/null; then
    echo "未检测到pnpm，将使用npm"
    PKG_MANAGER="npm"
fi

if [ "$choice" = "1" ]; then
    echo "=============================================="
    echo "正在准备快速启动..."
    echo "这将安装必要依赖并启动应用"
    echo "=============================================="
    
    echo "正在安装依赖，请稍候..."
    $PKG_MANAGER install
    
    if [ $? -ne 0 ]; then
        echo "=============================================="
        echo "依赖安装失败！尝试使用淘宝镜像..."
        echo "=============================================="
        if [ "$PKG_MANAGER" = "npm" ]; then
            npm install --registry=https://registry.npm.taobao.org
        else
            pnpm install --registry=https://registry.npm.taobao.org
        fi
    fi
    
    echo "=============================================="
    echo "正在启动应用..."
    echo "启动后请访问: http://localhost:3000"
    echo "=============================================="
    
    # 尝试自动打开浏览器
    if command -v xdg-open &> /dev/null; then
        xdg-open http://localhost:3000 &
    elif command -v open &> /dev/null; then
        open http://localhost:3000 &
    fi
    
    $PKG_MANAGER start
elif [ "$choice" = "2" ]; then
    echo "=============================================="
    echo "高级选项"
    echo "1. 启动开发服务器 (电脑和手机同一网络访问)"
    echo "2. 构建项目 (生成手机可运行文件)"
    echo "=============================================="
    read -p "请输入高级选项 (1/2): " adv_choice
    
    if [ "$adv_choice" = "1" ]; then
        echo "正在安装依赖，请稍候..."
        $PKG_MANAGER install
        
        ip=$(hostname -I | awk '{print $1}')
        echo "=============================================="
        echo "开发服务器即将启动，请在浏览器中访问以下地址："
        echo "电脑: http://localhost:3000"
        echo "手机: http://$ip:3000 (需同一网络)"
        echo "=============================================="
        
        # 尝试自动打开浏览器
        if command -v xdg-open &> /dev/null; then
            xdg-open http://localhost:3000 &
        elif command -v open &> /dev/null; then
            open http://localhost:3000 &
        fi
        
        $PKG_MANAGER start
    elif [ "$adv_choice" = "2" ]; then
        echo "正在安装依赖，请稍候..."
        $PKG_MANAGER install
        
        echo "正在构建项目..."
        $PKG_MANAGER build
        
        echo "=============================================="
        echo "项目构建完成！"
        echo "生成的文件位于: $(pwd)/dist"
        echo "=============================================="
        
        # 打开文件夹
        if command -v xdg-open &> /dev/null; then
            xdg-open $(pwd)/dist &
        elif command -v open &> /dev/null; then
            open $(pwd)/dist &
        fi
    fi
elif [ "$choice" = "3" ]; then
    echo "=============================================="
    echo "离线运行模式"
    echo "=============================================="
    
    # 检查是否已构建
    if [ -f "dist/index.html" ]; then
        echo "检测到已构建的文件，正在启动离线模式..."
        
        # 尝试打开文件
        if command -v xdg-open &> /dev/null; then
            xdg-open dist/index.html &
        elif command -v open &> /dev/null; then
            open dist/index.html &
        else
            echo "请手动打开dist文件夹中的index.html"
        fi
    else
        echo "未检测到离线文件，正在构建..."
        $PKG_MANAGER install
        $PKG_MANAGER build
        
        echo "=============================================="
        echo "离线文件构建完成！"
        echo "正在启动离线模式..."
        
        if command -v xdg-open &> /dev/null; then
            xdg-open dist/index.html &
        elif command -v open &> /dev/null; then
            open dist/index.html &
        else
            echo "请手动打开dist文件夹中的index.html"
        fi
        echo "=============================================="
    fi
elif [ "$choice" = "4" ]; then
    echo "=============================================="
    echo "正在生成网页部署文件..."
    echo "这些文件可以上传到任何网站服务器"
    echo "=============================================="
    
    echo "正在安装依赖并构建..."
    $PKG_MANAGER install
    
    if [ $? -ne 0 ]; then
        echo "=============================================="
        echo "依赖安装失败！尝试使用淘宝镜像..."
        echo "=============================================="
        if [ "$PKG_MANAGER" = "npm" ]; then
            npm install --registry=https://registry.npm.taobao.org
        else
            pnpm install --registry=https://registry.npm.taobao.org
        fi
    fi
    
    echo "正在构建网页文件..."
    $PKG_MANAGER build
    
    echo "=============================================="
    echo "网页部署文件生成完成！"
    echo "文件位置: $(pwd)/dist"
    echo "您可以将此文件夹中的所有文件上传到网站服务器"
    echo "=============================================="
    
    # 打开文件夹
    if command -v xdg-open &> /dev/null; then
        xdg-open $(pwd)/dist &
    elif command -v open &> /dev/null; then
        open $(pwd)/dist &
    fi
else
    echo "无效选项，请重新运行并输入1、2、3或4"
fi

echo "按任意键退出..."
read -n 1 -s