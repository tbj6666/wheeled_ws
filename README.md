# 机器人控制系统工作空间

这是一个模块化的轮式机器人控制系统，按职责划分为六个核心模块。

## 目录结构

```
.
├── app/             # 移动端/Web 控制应用（用户交互界面）
├── main_control/    # 中央控制单元（任务调度、状态机、指令分发）
├── chassis_control/ # 底盘运动控制（速度/角速度闭环、运动学解算）
├── driver/          # 底层硬件驱动（电机、编码器、IMU、传感器接口）
├── navigation/      # 定位与建图（SLAM、里程计、传感器融合）
└── path_planning/   # 全局/局部路径规划（A*、DWA、避障）
```

## 模块说明

| 模块 | 职责 | 关键技术 |
|------|------|----------|
| app | 人机交互、远程监控、任务下发 | Flutter / Web / ROSBridge |
| main_control | 任务调度、状态机管理、模块间通信 | ROS2 / 状态机框架 |
| chassis_control | 速度闭环、运动学正逆解 | PID / 差速/阿克曼模型 |
| driver | 硬件抽象层、电机/传感器驱动 | HAL / 设备树 |
| navigation | 定位、建图、传感器融合 | SLAM / EKF / AMCL |
| path_planning | 全局与局部路径生成、避障 | A* / Dijkstra / DWA / RRT |

## 快速开始

```bash
git clone https://github.com/tbj6666/wheeled_ws.git
cd wheeled_ws
```
