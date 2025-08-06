@echo off
echo ==============================================
echo          和美缘 婚恋网 - 启动菜单
echo ==============================================
echo 检测到可能的运行问题，已更新启动程序
echo ==============================================
echo 请选择操作:
echo 1. 快速启动 (推荐)
echo 2. 高级选项 (开发/构建)
echo 3. 离线运行模式 (无需网络)
echo 4. 生成网页部署文件 (用于上传到网站服务器)
echo ==============================================
set /p choice=请输入选项 (1/2/3): 

:: 检查Node.js是否安装
where node >nul 2>nul
if %errorlevel% neq 0 (
    echo ==============================================
    echo 错误：未检测到Node.js环境
    echo 这是导致程序无法运行的常见原因
    echo 请先安装Node.js (建议版本16.x或更高):
    echo https://nodejs.org/
    echo 安装完成后请重新运行此程序
    echo ==============================================
    pause
    exit /b 1
)

:: 检查Node.js版本
for /f "tokens=1,2 delims=v." %%a in ('node -v') do (
    set "NODE_VERSION=%%b"
)
if %NODE_VERSION% lss 16 (
    echo ==============================================
    echo 警告：Node.js版本过低 (当前v%NODE_VERSION%)
    echo 建议安装Node.js 16.x或更高版本以获得最佳体验
    echo ==============================================
    set /p version_choice=是否继续使用当前版本? (y/n): 
    if /i not "%version_choice%"=="y" (
        echo 请访问 https://nodejs.org/ 安装新版本
        pause
        exit /b 1
    )
)

:: 检查包管理器
set "PKG_MANAGER=pnpm"
where pnpm >nul 2>nul
if %errorlevel% neq 0 (
    echo 未检测到pnpm，将使用npm
    set "PKG_MANAGER=npm"
)

if "%choice%"=="1" (
    echo ==============================================
    echo 正在准备快速启动...
    echo 这将安装必要依赖并启动应用
    echo ==============================================
    
    echo 正在安装依赖，请稍候...
    %PKG_MANAGER% install
    
    if %errorlevel% neq 0 (
        echo ==============================================
        echo 依赖安装失败！尝试使用淘宝镜像...
        echo ==============================================
        if "%PKG_MANAGER%"=="npm" (
            npm install --registry=https://registry.npm.taobao.org
        ) else (
            pnpm install --registry=https://registry.npm.taobao.org
        )
    )
    
    if %errorlevel% neq 0 (
        echo ==============================================
        echo 淘宝镜像安装也失败了！尝试强制安装...
        echo ==============================================
        echo 请尝试手动输入以下命令安装依赖：
        echo %PKG_MANAGER% install --force
        set /p install_choice=是否现在执行此命令? (y/n): 
        if /i "%install_choice%"=="y" (
            %PKG_MANAGER% install --force
            if %errorlevel% neq 0 (
                echo ==============================================
                echo 仍然安装失败！请尝试以下解决方法：
                echo 1. 检查网络连接是否正常
                echo 2. 关闭防火墙或安全软件后重试
                echo 3. 手动安装依赖：%PKG_MANAGER% install
                echo 4. 如果持续失败，请联系技术支持
                echo ==============================================
                pause
                exit /b 1
            )
        ) else (
            echo 已取消安装，程序无法启动
            pause
            exit /b 1
        )
    )
    
    echo ==============================================
    echo 正在启动应用...
    echo 启动后将自动打开浏览器
    echo 如果没有自动打开，请访问: http://localhost:3000
    echo 如果启动失败，请尝试选项3的离线运行模式
    echo ==============================================
    start http://localhost:3000
    %PKG_MANAGER% start
    
    if %errorlevel% neq 0 (
        echo ==============================================
        echo 应用启动失败！尝试离线模式...
        echo ==============================================
        set /p offline_choice=是否切换到离线运行模式? (y/n): 
        if /i "%offline_choice%"=="y" (
            :: 检查是否已构建
            if exist "dist\index.html" (
                echo 检测到已构建的文件，正在启动离线模式...
                start dist\index.html
                echo 已尝试打开离线版本
                echo 如果没有自动打开，请手动打开dist文件夹中的index.html
            ) else (
                echo 未检测到离线文件，正在构建...
                %PKG_MANAGER% build
                
                if %errorlevel% neq 0 (
                    echo ==============================================
                    echo 构建离线文件失败！请尝试手动构建：
                    echo %PKG_MANAGER% build
                    echo ==============================================
                    pause
                    exit /b 1
                )
                
                echo ==============================================
                echo 离线文件构建完成！
                echo 正在启动离线模式...
                start dist\index.html
                echo ==============================================
            )
        )
    )
    
) else if "%choice%"=="2" (
    echo ==============================================
    echo 高级选项
    echo 1. 启动开发服务器 (电脑和手机同一网络访问)
    echo 2. 构建项目 (生成手机可运行文件)
    echo ==============================================
    set /p adv_choice=请输入高级选项 (1/2): 
    
    if "%adv_choice%"=="1" (
        echo 正在安装依赖，请稍候...
        %PKG_MANAGER% install
        
        if %errorlevel% neq 0 (
            echo ==============================================
            echo 依赖安装失败！尝试使用淘宝镜像...
            echo ==============================================
            if "%PKG_MANAGER%"=="npm" (
                npm install --registry=https://registry.npm.taobao.org
            ) else (
                pnpm install --registry=https://registry.npm.taobao.org
            )
        )
        
        if %errorlevel% neq 0 (
            echo ==============================================
            echo 淘宝镜像安装也失败了！
            echo 请检查网络连接或尝试手动安装依赖
            echo ==============================================
            pause
            exit /b 1
        )
        
        echo 依赖安装完成，正在获取本机IP地址...
        for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /i "IPv4 Address" ^| findstr /v "127.0.0.1"') do (
            set "ip=%%a"
            goto :found
        )
        :found
        set ip=%ip:~1%
        echo ==============================================
        echo 开发服务器即将启动，请在浏览器中访问以下地址：
        echo 电脑: http://localhost:3000
        echo 手机: http://%ip%:3000 (需同一网络)
        echo ==============================================
        echo 正在启动程序...
        start http://localhost:3000
        %PKG_MANAGER% start
    ) else if "%adv_choice%"=="2" (
        echo 正在安装依赖，请稍候...
        %PKG_MANAGER% install
        
        if %errorlevel% neq 0 (
            echo ==============================================
            echo 依赖安装失败！尝试使用淘宝镜像...
            echo ==============================================
            if "%PKG_MANAGER%"=="npm" (
                npm install --registry=https://registry.npm.taobao.org
            ) else (
                pnpm install --registry=https://registry.npm.taobao.org
            )
        )
        
        if %errorlevel% neq 0 (
            echo ==============================================
            echo 依赖安装失败！无法继续构建
            echo 请检查网络连接或手动安装依赖
            echo ==============================================
            pause
            exit /b 1
        )
        
        echo 正在构建项目...
        %PKG_MANAGER% build
        
        if %errorlevel% neq 0 (
            echo ==============================================
            echo 构建失败！请尝试以下命令清理缓存后重试：
            echo %PKG_MANAGER% cache clean --force
            echo ==============================================
            pause
            exit /b 1
        )
        
        echo ==============================================
        echo 项目构建完成！
        echo 生成的文件位于: %cd%\dist
        echo 您可以将此文件夹复制到手机，使用支持本地HTML的应用打开
        echo ==============================================
        start explorer %cd%\dist
    )
) else if "%choice%"=="3" (
    echo ==============================================
    echo 离线运行模式
    echo ==============================================
    
    :: 检查是否已构建
    if exist "dist\index.html" (
        echo 检测到已构建的文件，正在启动离线模式...
        start dist\index.html
        echo 已尝试打开离线版本
        echo 如果没有自动打开，请手动导航到以下路径：
        echo %cd%\dist\index.html
        echo 您可以复制此路径到文件资源管理器中打开
    ) else (
        echo 未检测到离线文件，正在构建...
        echo 此过程需要网络连接和几分钟时间
        
        %PKG_MANAGER% install
        
        if %errorlevel% neq 0 (
            echo ==============================================
            echo 依赖安装失败！尝试使用淘宝镜像...
            echo ==============================================
            if "%PKG_MANAGER%"=="npm" (
                npm install --registry=https://registry.npm.taobao.org
            ) else (
                pnpm install --registry=https://registry.npm.taobao.org
            )
        )
        
        if %errorlevel% neq 0 (
            echo ==============================================
            echo 依赖安装失败！无法构建离线文件
            echo 请检查网络连接后重试
            echo ==============================================
            pause
            exit /b 1
        )
        
        %PKG_MANAGER% build
        
        if %errorlevel% neq 0 (
            echo ==============================================
            echo 构建失败！请尝试以下命令清理缓存后重试：
            echo %PKG_MANAGER% cache clean --force
            echo ==============================================
            pause
            exit /b 1
        )
        
        echo ==============================================
        echo 离线文件构建完成！
        echo 正在启动离线模式...
        start dist\index.html
        echo 如果没有自动打开，请手动导航到：
        echo %cd%\dist\index.html
        echo ==============================================
    )
) else if "%choice%"=="4" (
    echo ==============================================
    echo 正在生成网页部署文件...
    echo 这些文件可以上传到任何网站服务器
    echo ==============================================
    
    echo 正在安装依赖并构建...
    %PKG_MANAGER% install
    
    if %errorlevel% neq 0 (
        echo ==============================================
        echo 依赖安装失败！尝试使用淘宝镜像...
        echo ==============================================
        if "%PKG_MANAGER%"=="npm" (
            npm install --registry=https://registry.npm.taobao.org
        ) else (
            pnpm install --registry=https://registry.npm.taobao.org
        )
    )
    
    echo 正在构建网页文件...
    %PKG_MANAGER% build
    
    echo ==============================================
    echo 网页部署文件生成完成！
    echo 文件位置: %cd%\dist
    echo 您可以将此文件夹中的所有文件上传到网站服务器
    echo ==============================================
    
    start explorer %cd%\dist
) else (
    echo 无效选项，请重新运行并输入1、2、3或4
)

pause