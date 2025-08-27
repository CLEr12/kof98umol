@echo off
chcp 936 >nul
title 网络连接监控器 - 美化版

rem ========== 用户配置区域 ==========
set All_Processes=HD-Player.exe dnplayer.exe NemuPlayer.exe MEmu.exe MEmuHeadless.exe Nox.exe NoxVMHandle.exe
set Check_Interval=5
set Reliable_Server=114.114.114.114
set LogFile=network_monitor.log
rem ========== 配置结束 ==========

rem 初始化美观的日志文件头
echo. >> "%LogFile%"
echo =============================================== >> "%LogFile%"
echo   网络监控脚本启动 [%date% %time%]             >> "%LogFile%"
echo =============================================== >> "%LogFile%"
echo 监控进程: %All_Processes% >> "%LogFile%"
echo =============================================== >> "%LogFile%"
echo. >> "%LogFile%"

echo ===============================================
echo   网络监控脚本启动
echo ===============================================
echo 监控进程: %All_Processes%
echo 检查间隔: %Check_Interval%秒
echo 日志文件: %LogFile%
echo.

:loop
echo [%time%] 检查网络连接...

rem 使用更可靠的网络检测方法
ping -n 2 -w 2000 %Reliable_Server% >nul
set network_status=%errorlevel%

rem 调试信息：显示ping结果
echo Ping返回值: %network_status%

if %network_status% equ 0 (
    echo [OK] 网络连接正常
    echo [%time%] STATUS: 网络正常 >> "%LogFile%"
    
    rem 显示当前运行的模拟器状态
    setlocal enabledelayedexpansion
    set /a running_count=0
    set running_processes=
    
    for %%P in (%All_Processes%) do (
        tasklist /FI "IMAGENAME eq %%P" 2>nul | find /I "%%P" >nul
        if !errorlevel! equ 0 (
            set /a running_count+=1
            set running_processes=!running_processes! %%P
        )
    )
    
    if !running_count! gtr 0 (
        echo [GAME] 运行中: !running_count! 个模拟器 [!running_processes!]
        echo [%time%] INFO: 运行 !running_count! 个模拟器 [!running_processes!] >> "%LogFile%"
    ) else (
        echo [INFO] 当前没有模拟器运行
        echo [%time%] INFO: 无运行中模拟器 >> "%LogFile%"
    )
    endlocal
    
) else (
    echo [ERROR] 检测到网络断开！
    echo [%time%] ALERT: 网络断开 >> "%LogFile%"
    echo [%time%] ACTION: 开始处理模拟器进程 >> "%LogFile%"
    
    setlocal enabledelayedexpansion
    set /a closed_count=0
    set /a running_count=0
    set running_processes=
    
    rem 检测当前运行的模拟器进程
    for %%P in (%All_Processes%) do (
        tasklist /FI "IMAGENAME eq %%P" 2>nul | find /I "%%P" >nul
        if !errorlevel! equ 0 (
            echo [FOUND] 发现进程: %%P
            set /a running_count+=1
            set running_processes=!running_processes! %%P
        )
    )
    
    if !running_count! gtr 0 (
        echo [COUNT] 共发现: !running_count! 个运行中进程
        echo [%time%] INFO: 发现 !running_count! 个运行进程 >> "%LogFile%"
        echo.
        echo [START] 开始关闭进程...
        echo -----------------------------------------------
        
        for %%P in (!running_processes!) do (
            echo [KILL] 正在关闭: %%P
            echo [%time%] ACTION: 尝试关闭 %%P >> "%LogFile%"
            
            taskkill /f /im "%%P" >nul 2>&1
            if errorlevel 1 (
                echo [FAIL] 关闭失败: %%P
                echo [%time%] ERROR: 关闭 %%P 失败 >> "%LogFile%"
            ) else (
                echo [SUCCESS] 成功关闭: %%P
                echo [%time%] SUCCESS: 已关闭 %%P >> "%LogFile%"
                set /a closed_count+=1
            )
        )
        
        echo.
        echo [RESULT] 关闭完成: 成功关闭 !closed_count!/!running_count! 个进程
        echo [%time%] RESULT: 关闭 !closed_count!/!running_count! 个进程 >> "%LogFile%"
        
    ) else (
        echo [INFO] 未发现运行的模拟器进程
        echo [%time%] INFO: 无运行中进程，无需操作 >> "%LogFile%"
    )
    
    echo.
    echo [WAIT] 监控继续运行，等待网络恢复...
    echo [%time%] STATUS: 等待网络恢复 >> "%LogFile%"
    echo -----------------------------------------------
    echo.
    
    endlocal
)

timeout /t %Check_Interval% /nobreak >nul
goto loop