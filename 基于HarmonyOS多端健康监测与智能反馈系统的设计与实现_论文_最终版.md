# 基于HarmonyOS多端健康监测与智能反馈系统的设计与实现

学位论文原创性声明

学位论文知识产权及使用授权声明书

 

本人贺佳锋，学号202201080111，声明所呈交的学位论文《基于HarmonyOS多端健康监测与智能反馈系统的设计与实现》是我在导师李小智的指导下进行研究工作所取得的研究成果。尽我所知，除文中已经注明引用的内容和致谢的地方外，本论文不包含其他个人或集体已经发表或撰写过的研究成果，不包含通过人工智能AI生成的研究成果，也不包含本人或他人已申请学位或其他用途使用过的成果。对本文的研究做出重要贡献的个人和集体，均已在文中作了明确说明并表示谢意。本学位论文若有不实或者侵犯他人权利的，本人愿意承担一切相关的法律责任。

本人在导师指导下所完成的学位论文及相关成果，知识产权归属湖南中医药大学。本人完全了解湖南中医药大学有关保存、使用学位论文的规定，允许本论文被查阅和借阅，学校有权保留学位论文并向国家有关部门或机构送交论文的纸质版和电子版，有权将本论文的全部或部分内容编入有关数据库进行检索，可以采用任何复制手段保存和汇编本论文。本人保证毕业离校后，发表本论文或使用本论文成果时署名单位仍为湖南中医药大学。

保密论文解密后适用本声明。

 

 

 

 

**作者签名：**                         **日期：        年     月     日**   

 

**导师签名：**                         **日期：        年     月     日**          

 

 


基于HarmonyOS多端健康监测与智能反馈系统

的设计与实现

 

 摘要 

 

随着物联网技术与移动互联网的深度融合，智慧健康已成为信息技术应用的重要领域。在"健康中国2030"战略背景下，个人健康管理的需求从单一的身体指标监测向全场景、全天候的主动健康管理转变。然而，当前的健康管理应用普遍面临着设备孤岛和数据碎片化的挑战，用户在多设备间切换时无法获得连续统一的服务体验。本文基于HarmonyOS分布式操作系统，设计并实现了一款多端健康监测与智能反馈系统（HMHealthy）。系统采用MVVM设计模式，基于ArkTS语言和ArkUI声明式框架，实现了健康数据实时监测、个性化运动计划制定、跨端社交互动等核心功能。系统集成了智能AI监测能力，通过智能算法对用户健康数据进行分析预测，提供个性化健康建议；创新引入智能AI对话功能，采用OpenClaw思想内核，将对话转化为指令执行，用户可通过自然语言交互实现自动添加运动计划、发表社交帖子等智能操作。系统设计了基于分布式关系型数据库的数据同步机制，确保运动记录、计划进度等关键数据在局域网内快速同步；实现了基于分布式数据对象的跨端体验接续功能，使用户阅读健康资讯或浏览社交动态时能从手机无缝流转至平板，保持阅读进度和交互状态一致性；利用分布式文件系统解决了多设备间图片资源共享难题。测试结果表明，系统在多设备组网环境下运行稳定，分布式数据同步延迟低，应用启动流畅，实现了"一次记录，多端同步；一处开始，多端接续"的智慧体验。

 

**关键词****：**HarmonyOS  分布式架构  健康监测  ArkTS  多端协同  数据同步





![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps1.png)

**Design and Implementation of a Multi-Terminal Health Monitoring and Intelligent Feedback System Based on HarmonyOS**

 

**ABSTRACT**

 

With the deep integration of Internet of Things technology and mobile Internet, smart healthcare has become an important application area of information technology. Under the "Healthy China 2030" strategy, the demand for personal health management has shifted from single physical index monitoring to proactive health management across all scenarios and around the clock. However, current health management applications generally face challenges of device silos and data fragmentation, causing users to be unable to obtain a continuous and unified service experience when switching between different devices. This paper, based on Huawei HarmonyOS distributed operating system, designs and implements a multi-terminal health monitoring and intelligent feedback system (HMHealthy). The system adopts MVVM design pattern, using ArkTS language and ArkUI declarative framework, implementing core functions including real-time health data monitoring, intelligent formulation and execution of personalized exercise plans, and cross-terminal social interaction. The system integrates intelligent AI monitoring capabilities, using intelligent algorithms to analyze and predict user health data, providing personalized health recommendations. Furthermore, the system innovatively introduces intelligent AI dialogue functionality, adopting OpenClaw core ideas to transform dialogue into command execution operations; users can interact with the AI agent within the application using natural language, enabling intelligent operations such as automatically adding suitable exercise plans and posting social forum topics. A data synchronization mechanism based on distributed relational databases is designed to ensure quick synchronization of key data such as exercise records and plan progress within the local area network; a cross-terminal experience continuation feature based on distributed data objects is implemented, allowing users to seamlessly transition from phone to tablet when reading health information or browsing social updates, maintaining reading progress and interaction state consistency; and a distributed file system is used to solve the problem of image resource sharing across multiple devices. Test results show that the HMHealthy system runs stably in a multi-device network environment, with low latency in distributed data synchronization and smooth application launch, achieving a smart experience of "record once, sync across multiple terminals; start in one place, continue on multiple terminals."

 

**Key words：**HarmonyOS  Distributed Architecture  Health Monitoring  ArkTS  

Multi-Terminal Collaboration  Data Synchronization



目录



[第1章  绪论 ](#_Toc31973 )

[1.1  研究背景与意义 ](#_Toc7358 )

[1.2  国内外研究现状 ](#_Toc21942 )

[1.3  论文主要工作与创新点 ](#_Toc28338 )

[第2章  相关技术综述 ](#_Toc28615 )

[2.1  HarmonyOS系统架构深度解析 ](#_Toc347 )

[2.1.1 分层架构设计 ](#_Toc25428 )

[2.1.2 微内核与分布式软总线 ](#_Toc14777 )

[2.2  ArkTS语言与ArkUI框架机制 ](#_Toc16459 )

[2.3  分布式关键技术原理 ](#_Toc21315 )

[2.4  本地持久化与SQLite技术 ](#_Toc6781 )

[第3章  需求分析与总体设计 ](#_Toc10201 )

[3.1  需求分析 ](#_Toc27737 )

[3.2  系统总体架构设计 ](#_Toc22544 )

[3.2.1  MVVM架构分层 ](#_Toc11381 )

[3.2.2  工程结构设计 ](#_Toc24342 )

[3.2.3  关键技术选型 ](#_Toc5238 )

[3.3  详细功能模块设计 ](#_Toc13952 )

[3.4  详细功能模块设计 ](#_Toc19472 )

[第4章  系统详细设计与实现 ](#_Toc4546 )

[4.1  开发环境搭建与工程结构解析 ](#_Toc314 )

[4.2  多端适配UI实现策略 ](#_Toc13852 )

[4.3  核心业务功能实现 ](#_Toc32455 )

[4.3.1  首页活动圆环实现 ](#_Toc23363 )

[4.3.2  运动打卡与智能监测 ](#_Toc7428 )

[4.3.3  社交功能与智能AI对话 ](#_Toc8727 )

[4.3.4  智能健康报告生成 ](#_Toc1035 )

[4.3.5  后台通知服务 ](#_Toc23062 )

[4.4  分布式协同功能深度实现 ](#_Toc13804 )

[4.4.1  分布式数据库同步 ](#_Toc21368 )

[4.4.2  跨端接续体验 ](#_Toc18138 )

[4.4.3  分布式文件共享 ](#_Toc11028 )

[第5章  系统测试与分析 ](#_Toc7161 )

[5.1  测试环境与策略 ](#_Toc9852 )

[5.2  功能测试用例与结果 ](#_Toc3471 )

[5.3  性能与稳定性测试分析 ](#_Toc10740 )

[5.4  兼容性与适配测试 ](#_Toc28565 )

[第6章  系统测试与分析 ](#_Toc24373 )

[6.1  测试环境与策略 ](#_Toc23550 )

[6.2  存在不足与改进方向 ](#_Toc6930 )

[致谢 ](#_Toc13373 )

[参考文献 ](#_Toc16760 )

 

 

 

 



 



# 第1章  绪论

 

## 1.1  研究背景与意义

随着全球经济的发展和生活水平的提高，公众的健康意识迎来了空前的觉醒。根据世界卫生组织（WHO）的报告，慢性病和亚健康状态正成为威胁人类健康的主要因素。在中国，"健康中国2030"规划纲要明确提出，要充分利用移动互联网、物联网、大数据等新一代信息技术，推动健康服务从"以治疗为中心"向"以健康管理为中心"转变[1]。与此同时，人工智能技术的飞速发展为健康管理领域带来了新的机遇。智能AI算法能够对海量的健康数据进行深度分析和挖掘，实现对用户健康状况的精准监测和预测，为个性化的健康干预提供科学依据。智能监测技术通过传感器、可穿戴设备等手段，实时采集用户的生理指标和运动数据，结合AI算法进行分析，能够及时发现健康风险并提供预警，从而实现从被动治疗到主动预防的转变。

在这一宏观背景下，数字健康产业蓬勃发展。智能手机、智能手环、智能手表、体脂秤等各类智能终端设备迅速普及，成为了个人健康数据的采集入口[2]。人们习惯于通过APP记录步数、监测睡眠、管理饮食。然而，随着用户拥有的智能设备数量不断增加，如何让这些分散在不同设备上的数据和能力协同工作，为用户提供一致、连贯的服务体验，成为了一个亟待解决的问题。

尽管市场上的健康类APP层出不穷，但绝大多数应用的设计理念仍停留在"单机时代"或"云端同步时代"，在多设备协同方面存在显著痛点。用户的数据被割裂在不同的设备和APP中。例如，用户在手机上记录的户外跑步轨迹，无法直接同步到平板上进行大屏地图回放；智能手表采集的心率数据，往往只能在配套的特定APP中查看，难以被第三方应用调用进行综合分析。当用户在不同设备间切换时，任务往往会被中断。例如，用户在家中通过手机投屏跟随健身视频运动，中途手机来电，视频播放即被中断；或者用户在平板上阅读一篇深度的健康科普文章，出门时想在手机上继续阅读，通常需要复制链接或重新搜索，无法实现进度的无缝接续。传统的跨端同步主要依赖云端服务器[3]。设备A上传数据到云端，设备B从云端拉取。这种方式不仅时效性差，而且在地下室、户外等弱网或无网环境下，多设备协同功能往往完全失效。

针对上述问题，本课题基于HarmonyOS的分布式能力，研究并开发一套多端健康监测与智能反馈系统[4]。其研究意义主要体现在以下几个方面。在理论探索方面，深入探索HarmonyOS分布式架构在垂直业务领域的应用范式，验证分布式软总线、分布式数据管理等关键技术在解决"设备孤岛"问题上的有效性，为后续的分布式应用开发提供理论依据和技术积累。在应用实践方面，构建一套真正以用户为中心、跨设备无缝流转的健康管理系统，解决传统应用体验割裂的痛点。通过本地优先的分布式同步策略，提升系统在弱网环境下的可用性，为用户提供更高效、更便捷的健康管理工具。系统创新性地集成了智能AI对话功能，用户可以直接与应用内的AI智能体进行自然语言交互，实现自动添加合适的运动计划、发表社交论坛帖子等智能操作，极大地提升了用户的使用便捷性和智能化体验。这种基于OpenClaw理念的智能体架构，代表了下一代智能应用的发展方向，为用户提供了更加自然、直观的交互方式。在生态示范方面，本系统的实现展示了"一次开发，多端部署"的高效开发模式，对于推动HarmonyOS生态繁荣，引导开发者从"单设备思维"转向"全场景思维"具有积极的示范作用。

## 1.2  国内外研究现状 

在移动健康领域，以Apple和Google为代表的科技巨头起步较早，并建立了相对完善的生态体系。Apple推出了HealthKit框架，作为iOS生态中健康数据的中央仓库。它允许经过用户授权的第三方应用读写健康数据（如步数、睡眠、营养摄入等）。Apple Health通过iCloud实现了iPhone、Apple Watch、iPad等设备间的数据同步。然而，Apple的生态系统相对封闭，其核心体验高度依赖于Apple自研硬件，且设备间的直接通信能力（如AirDrop）主要用于文件传输，在应用状态的实时流转方面仍有局限，且跨设备协同主要依赖云端中转，实时性受到网络制约。Google推出了Google Fit平台，旨在构建Android生态的健康数据中心。它提供了一套RESTful API和Android SDK，允许开发者存储和访问传感器数据。但由于Android系统的开源特性，导致设备碎片化极其严重。不同手机厂商往往会在Android基础上深度定制，构建自己的健康服务（如Samsung Health），导致跨品牌、跨设备的协同体验极差。此外，Android原生的多设备协同能力较弱，通常需要依赖第三方框架或复杂的蓝牙/Wi-Fi P2P开发来实现近场通信。

国内的健康管理应用市场竞争激烈，Keep、咕咚、悦跑圈等应用凭借优质的内容服务（如健身课程、马拉松赛事）积累了海量用户。这些应用在"内容"和"社交"层面做得非常出色，但在"多端协同"的技术架构上仍较为传统。目前的典型架构是"客户端-服务器"模式。所有数据均以上传云端为最终一致性标准。虽然这种方式保证了数据的持久化备份，但在多设备实时交互场景下表现不佳。例如，很少有应用能实现"手机控制平板上的健身视频播放进度"或"手表实时同步心率给平板大屏显示"这样的深度协同功能。这主要是受限于Android/iOS系统底层能力的限制，应用层难以直接调用底层通信链路来构建高效的设备间通道。

HarmonyOS自2019年发布以来，其核心的"分布式技术"引起了学术界和工业界的广泛关注。HarmonyOS提出了"超级终端"的概念，旨在通过软总线技术将多个物理设备虚拟化为一个逻辑设备。目前，关于HarmonyOS的研究主要集中在以下几个方向。底层机制研究主要分析分布式软总线的通信协议、异构组网原理及安全性设计。性能优化研究探讨如何在受限网络带宽下优化分布式任务调度的时延和能耗。应用场景探索早期的Demo主要集中在简单的"多屏协同"办公场景或"遥控器"类应用。在健康管理领域的深度应用尚处于起步阶段。现有的开源项目或示例代码大多仅展示了基础的数据同步功能，缺乏对复杂业务逻辑（如复杂的运动计划状态流转、图文混排的社交动态同步）的完整实现，也缺乏对实际用户体验（如UI在不同尺寸屏幕上的精细化适配）的深入打磨。因此，设计一个功能完备、架构规范、体验优秀的多端健康系统，对于填补当前的研究空白具有重要价值。

## 1.3  论文主要工作与创新点

在移动健康领域，以Apple和Google为代表的科技巨头起步较早，并建立了相对完善的生态体系。Apple推出了HealthKit框架，作为iOS生态中健康数据的中央仓库。

本文的主要工作围绕系统的架构设计、核心功能实现及分布式协同体验展开。构建了多端适配的响应式UI交互体系。针对手机和平板两种截然不同的屏幕形态和交互习惯，系统并未采用简单的等比缩放方案，而是基于ArkUI的栅格布局和断点系统，设计了一套深度自适应的UI架构。在手机端，采用底部导航栏和单列流式布局，强调单手操作的便捷性；在平板端，自动切换为侧边导航栏和多列分栏布局，充分利用大屏优势展示更多信息密度。这种一次开发，多端部署的实践，显著降低了开发维护成本，同时保证了用户体验的一致性。

设计并实现了本地优先的数据持久化方案。为了保证系统在弱网或离线环境下的高可用性，系统放弃了纯云端的架构，转而采用了RelationalStore构建本地SQLite数据库作为核心数据源。精心设计了符合第三范式的数据库模式，包含plans（运动计划）、plan_records（打卡流水记录）、posts（社交帖子）、following（关注列表）等核心数据表。不仅实现了基础的CRUD操作，还针对运动记录查询这一痛点，优化了SQL查询逻辑，能够基于时间轴准确还原用户的每一次运动明细，而非仅仅展示已完成的计划。

深度应用分布式协同技术解决体验断点。分布式数据库同步方面，利用HarmonyOS的分布式数据服务（DDS），将plans、plan_records、posts等核心表配置为分布式表。在局域网组网环境下，任何一端的数据变更（如手机端完成打卡），都会触发底层的自动同步机制，平板端通过监听dataChange事件即可实时刷新UI，实现了秒级的数据一致性。分布式对象接续方面，针对用户在阅读长文或浏览社交动态时的跨端切换需求，系统利用分布式数据对象实现了状态的实时共享。当用户在手机上打开某个帖子详情时，平板端能即时感知并弹出接续阅读提示，点击后即可无缝跳转至同一内容的同一进度，极大提升了体验的连续性。分布式文件共享方面，解决了多端图片资源访问的难题。在发布带图动态时，系统利用分布式文件系统将图片复制到共享目录，使得并未存储原图的设备也能直接加载和显示图片，打破了设备间的文件物理隔离。设计并实现了智能健康报告生成机制，基于用户本周运动数据和健康趋势，利用AI生成个性化周度健康报告，为用户提供科学的健康分析和改进建议。构建了分层通知服务体系，支持运动状态、社交互动、日报推送等多种通知类型，通过ReminderAgent实现定时提醒功能，提升用户健康管理的主动性和持续性。

 



# 第2章  相关技术综述

 

## 2.1  HarmonyOS系统架构深度解析

HarmonyOS是一款面向万物互联时代的全新的、独立的智能终端操作系统。与传统的Android或iOS系统不同，HarmonyOS在架构设计之初就确立了解耦和弹性的原则。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps2.jpg) 

图2-1  HarmonyOS分层架构设计图

### **2.1.1 分层架构设计**

HarmonyOS采用了分层架构设计，从下至上依次为内核层、系统服务层、框架层和应用层[6]。内核层采用多内核设计（Linux内核 + LiteOS），通过内核抽象层屏蔽底层差异，支持从KB级内存的IoT设备到GB级内存的手机/平板的灵活部署。系统服务层是HarmonyOS的核心能力集合，提供了分布式软总线、分布式数据管理、分布式任务调度等关键服务。这些服务以系统能力的形式对外暴露，本系统主要依赖这一层提供的分布式能力。框架层为应用开发提供了用户程序框架和Ability框架。它提供了Java/C++/ArkTS等多语言支持，管理应用的生命周期和调度。应用层包括系统应用和第三方应用。本系统即属于应用层，完全基于ArkTS框架开发。

### **2.1.2 微内核与分布式软总线**

HarmonyOS在设计上融合了微内核的理念。传统的宏内核（如Linux）将文件系统、驱动、网络协议栈等都放在内核空间，效率高但扩展性差，且单点故障可能导致系统崩溃。HarmonyOS通过将部分服务剥离到用户空间，提高了系统的安全性和模块化程度。特别是其分布式软总线技术，实际上是在内核层面实现了一种跨设备的虚拟总线，使得设备间的通信效率接近板级总线[7]。

## 2.2  ArkTS语言与ArkUI框架机制

ArkTS继承了TS的静态类型系统，并在编译期进行严格的类型检查。这对于构建大型复杂应用至关重要，能有效避免运行时的类型错误。在本系统的开发中，定义了严格的接口和类来描述数据模型，如PlanData和PostData。ArkTS采用了Actor并发模型，不同于传统的共享内存线程模型。每个Worker拥有独立的内存空间，通过消息传递进行通信。这种模型天然避免了死锁和竞态条件，提高了系统的稳定性。

ArkUI是一套构建分布式应用界面的声明式UI开发框架[8]。开发者只需描述界面应该是什么样，而无需关注如何绘制。框架会自动根据状态变化计算Diff，并更新UI。ArkUI后端采用C++编写的渲染引擎，通过RenderNode树直接对接GPU渲染，大幅提升了绘制性能。ArkUI提供了@State, @Prop, @Link, @Provide, @Consume, @StorageLink等装饰器。@State是组件内部私有状态，变化触发build重绘。@StorageLink是双向同步的全局状态，本系统利用它在任何页面监听currentBreakpoint的变化，实现响应式布局。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps3.jpg) 

图2-2  ArkUI状态管理装饰器示例图

 

## 2.3  分布式关键技术原理

分布式软总线是HarmonyOS通信的基石，它旨在解决不同设备间通信方式多样（WiFi, 蓝牙, USB等）、协议不兼容的难题。分布式软总线基于蓝牙BLE广播等技术，快速发现附近的信任设备，构建设备间的Mesh网络，形成超级终端[9]。它能够同时利用WiFi和蓝牙通道，根据业务对带宽和时延的需求，自动选择最优的传输通道（如大文件传输用WiFi Direct，控制指令用蓝牙BLE）。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps4.jpg) 

图2-3  分布式软总线组网示意图

HarmonyOS提供了分布式数据服务（DDS），支持应用程序数据在不同设备间进行相互同步。根据分布式系统的CAP理论（Consistency, Availability, Partition tolerance），在网络分区不可避免的情况下，必须在一致性和可用性之间做权衡。HarmonyOS的分布式数据库采用了最终一致性模型。它允许设备在离线状态下继续操作本地数据（保证可用性），待网络恢复后，通过Merkle Tree等算法快速比对差异，并进行数据合并（保证一致性）。

分布式任务调度基于分布式软总线、分布式数据管理等技术，构建了统一的分布式服务管理（SAMgr）机制。它支持对跨设备的应用进行远程启动、停止、连接和迁移。本系统的接续功能，本质上就是一种轻量级的状态迁移，通过同步Ability的内存状态（如页面栈、临时变量）到对端设备，实现无缝接续。

## 2.4  本地持久化与SQLite技术

关系型数据库是移动应用中最常用的数据持久化方式。HarmonyOS提供了RelationalStore API，封装了SQLite的底层能力。SQLite是一款轻量级、嵌入式的关系型数据库引擎。它支持标准的SQL-92语法，支持事务（ACID属性）。在本系统中，选择RDB而非KV存储（Preferences），主要是因为数据结构复杂、查询需求多变、数据量较大[10]。运动计划包含多个字段，且与打卡记录存在一对多的关联关系，RDB方便进行关联查询。需要按日期范围、按计划ID、按完成状态等多种条件筛选数据，SQL语言具有天然的优势。随着用户使用时间的增长，打卡记录会累积成千上万条，RDB在处理大量数据时的性能优于文件存储。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps5.jpg) 

图2-3  RelationalStore初始化示例图

 



# 第3章  需求分析与总体设计

 

## 3.1  需求分析

本系统的目标用户定位为关注个人健康、拥有多台智能终端设备（如手机+平板）的现代都市人群。用户早起准备晨跑，他拿起轻便的手机，打开HMHealthy应用，点击开始跑步计划。运动过程中，手机实时记录他的轨迹、配速和消耗。结束后，他查看今日目标达成情况，心情愉悦。晚上回到家，用户坐在沙发上，拿起大屏幕的平板。打开应用，无需任何手动同步操作，早上跑步的记录已经清晰地展示在历史记录的大图表中。他仔细查看了本周的运动趋势，发现有两天未达标，于是调整了下周的运动计划。用户在手机上浏览社区，看到一篇关于科学减脂的长文，觉得很有价值但手机屏幕太小看起来费劲。他点击接续按钮（或系统自动感知），平板上立刻弹窗提示。点击确认后，文章在平板上打开，且进度条准确停留在手机阅读的位置，他继续在平板上读完并点赞分享。

根据场景分析，系统需具备以下核心功能模块。用户管理模块需要用户昵称、头像、性别、身高、体重、出生日期作为输入，计算BMI指数，根据年龄和体重推荐基础代谢率，输出个人档案页面，包含BMI分析结果。运动计划管理模块需要展示系统预置的计划库（如初学者减脂、5公里跑），支持用户自定义创建计划，设置名称、周期（周数）、每日目标（时长/卡路里）、主题颜色，提供运动进行中界面，包含倒计时、心率模拟动画、暂停/结束控制，每次运动结束自动生成一条流水记录，关联对应计划。健康数据监测模块需要实时获取（或模拟）今日步数、消耗卡路里、运动时长，通过环形图直观展示今日目标的完成百分比。智能AI监测与分析模块需要集成智能AI算法，对用户的健康数据进行实时分析和预测，包括心率异常检测、运动强度评估、健康趋势预测等功能，为用户提供个性化的健康建议和运动指导[11]。智能AI对话模块需要集成基于OpenClaw理念的智能体架构，用户可以直接通过自然语言与应用内的AI智能体进行交互，实现自动添加合适的运动计划、发表社交论坛帖子等智能操作，系统通过自然语言处理技术理解用户意图，自动调用相应的业务接口完成操作，极大地提升了用户的使用便捷性和智能化体验。智能健康报告模块需要基于用户本周运动数据（运动时长、卡路里消耗、完成次数）和健康趋势（7天健康评分变化），利用AI算法生成个性化周度健康报告，包含鼓励性评价和下周运动建议。后台通知服务模块需要支持多种通知类型（运动状态、社交互动、日报推送），通过ReminderAgent实现每日定时提醒功能，支持晨报推送，确保用户及时获取健康信息。社交互动模块需要支持图文混排，上传本地图片，输入文字内容，支持点赞、收藏、评论，支持关注/取消关注其他用户，查看关注列表。多端协同模块需要手机端的打卡记录、关注操作、发布的帖子需实时同步至平板端，支持在设备间无缝切换阅读进度（Page Migration）。

在非功能性需求方面，应用启动时间（冷启动）应小于1秒，页面切换流畅无卡顿，列表滑动帧率保持在60fps以上。在网络良好的局域网环境下，多端数据同步延迟应控制在200ms以内，确保用户感知的实时性。界面需自动适配不同分辨率和屏幕方向（横/竖屏），无UI错位、遮挡或拉伸变形现象。支持深色模式（Dark Mode）。系统应具备异常处理能力，防止因网络中断或数据冲突导致的应用崩溃。

## 3.2  系统总体架构设计

为了降低模块间的耦合度，提高代码的可维护性和可扩展性，系统采用经典的MVVM（Model-View-ViewModel）架构模式[12]。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps6.png) 

图3-1  系统MVVM架构设计图

### **3.2.1  MVVM架构分层**

View（视图层）由ArkUI组件构成，负责界面的渲染和用户交互。包含Pages（如HomePage, PlanPage）和Components（如PlanCard, PostCard）以及各类Dialogs（弹窗）。该层只关注UI展示，不包含复杂的业务逻辑，通过@State等装饰器绑定ViewModel的数据。ViewModel（视图模型层）在ArkTS中，通常体现为页面的成员变量或独立的Controller类。它负责处理View层的用户交互事件（如点击按钮），调用Model层的方法获取数据，并将数据转换为View层易于展示的格式。Model（数据模型层）包含Data Entities（实体类）和Repositories（仓库类）。Entities定义数据结构，如PlanData, PostData。Repositories如PlanRepository, SocialRepository。它们封装了数据的增删改查逻辑，屏蔽了数据来源（本地数据库、网络API、内存缓存）的差异，向上层提供统一的异步API（Promise）。Data Source（数据源层）是最底层的数据存储，本系统主要使用RdbManager单例来操作SQLite数据库。

### **3.2.2  工程结构设计**

系统采用HarmonyOS推荐的一次开发，多端部署工程结构。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps7.jpg) 

图3-2  工程目录结构图

Common模块存放公共的基础能力，包括数据库管理类RdbManager、分布式工具类DistributedObjectUtil、通用UI组件（如TitleBar）、图片资源、常量定义等。这是所有Feature模块共享的基础库。Features模块按业务功能拆分为独立的HAP（Harmony Ability Package）或HAR（Harmony Archive），包括feature/home（首页模块，包含健康看板）、feature/plan（计划模块，包含计划列表、详情、执行页）、feature/social（社交模块，包含社区列表、详情、发布页）、feature/profile（个人中心模块，包含设置、报表）。Products模块作为工程的入口，分别配置phone和tablet两个产品目录。它们定义了各自的module.json5，引用所需的Features，并配置不同的应用图标、标签和适配策略。在编译时，构建系统会根据选择的产品目标，打包出适配对应设备的HAP包。

### **3.2.3  关键技术选型**

在关键技术选型方面，开发语言选择ArkTS (API 12+)，理由是官方推荐，性能优越，类型安全。UI框架选择ArkUI (Stage模型)，理由是声明式开发效率高，自带多端适配能力。数据库选择RelationalStore (SQLite)[13]，理由是支持复杂查询，支持分布式表配置。图片加载选择Image组件 + 分布式文件系统，理由是原生支持，结合分布式文件系统可解决跨端访问问题。

## 3.3  详细功能模块设计

为了降低模块间的耦合度，提高代码的可维护性和可扩展性，系统采用经典的MVVM（Model-View-ViewModel）架构模式。

首页是用户进入应用的第一屏，承担着概览全貌的作用。天气卡片展示实时天气及建议。根据天气情况（晴、雨、云）动态切换背景图，提供穿衣或运动建议。健康数据卡片展示心率、步数、消耗。平板端利用宽屏优势，采用多列网格布局（Grid），将三个指标横向排列；手机端受限于宽度，采用单列垂直布局（Column）。活动圆环仿照Apple Watch的经典设计，使用Canvas组件绘制动态的三色圆环，分别代表步数、运动时长、卡路里。圆环的进度通过动画（Animation）平滑过渡，直观展示今日目标的达成率。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps8.jpg) ![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps9.jpg)

图3-3  首页UI界面设计图（平板端/手机端）

健康数据卡片作为核心数据来源，根据watch端的传感器获取用户的远动数据、健康数据并同步到phone、tablet端[13]；并使用专门的算法去计算基于当前数据的用户健康评分；并根据健康评分生成小建议；同时也会根据运动量去实时的更新数据。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps10.jpg) 

图3-4  健康指数界面

进入AI对话功能时，用户能够根据当前天气情况获取运动建议；也可以对当前的健康指数进行提问，AI智能体自动获取用户的健康指数、天气情况等数据，生成合适的建议；同时能够识别用户的指令去操作应用数据的生成，如根据当前健康指数生成合适的运动计划并添加到当前的远动计划当中；让AI智能体不在停留简单的对话式环境，而是具备自主感知、自动操作的能力。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps11.jpg) 

图3-5  智能对话界面

运动计划管理模块的核心实体为PlanData（计划）和PlanRecord（记录）。计划状态流转包括未开始（新创建的计划）、进行中（用户点击开始后）、已完成（当累计进度达到100%）、已放弃（用户手动删除或过期未完成）。打卡逻辑方面，用户点击开始训练进入PlanExecuteDialog。该弹窗全屏覆盖，显示倒计时。倒计时结束后，系统会记录本次运动的时长、消耗及心情，并计算该次运动为计划贡献的进度值（例如总需1000分钟，本次30分钟，进度+3%），更新数据库。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps12.jpg) 

图3-6  运动打卡流程图

 

社交互动与协同模块采用经典的Feed流设计。列表页展示帖子卡片，包含作者头像、昵称、发布时间、文案摘要、九宫格图片预览、点赞/评论/收藏按钮。详情页展示完整内容及评论列表。支持接续入口，当系统检测到有其他设备在浏览时，显示接续提示。推荐关注设计LocalRecommendUser类，处理关注/取消关注逻辑。通过数据库的following表实现持久化，确保我的关注列表与推荐状态在多端保持一致。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps13.jpg) 

图3-7  社交模块Feed流设计图

个人中心与数据报表模块聚合用户所有维度的统计数据。核心功能是提供运动记录查询入口。之前版本仅显示已完成的计划，无法查看每日的运动流水。本次设计优化了查询逻辑，直接从plan_records表聚合数据，按时间倒序展示每一次打卡明细（如2023-10-01 晨跑 30分钟 200千卡），解决了用户无法追溯历史详情的痛点。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps14.jpg) 

图3-8  个人中心UI界面设计图

 

## 3.4  详细功能模块设计

系统核心数据库HMHealthy.db包含以下关键表结构。

表3-1 计划表

| 字段名         | 类型    | 描述                     | 主键 | 备注         |
| -------------- | ------- | ------------------------ | ---- | ------------ |
| id             | TEXT    | 计划唯一标识(UUID)       | 是   | 分布式同步键 |
| title          | TEXT    | 计划标题                 | 否   |              |
| totalWeeks     | INTEGER | 总周期(周)               | 否   |              |
| progress       | INTEGER | 当前进度(%)              | 否   |              |
| status         | INTEGER | 状态(1:进行中, 2:已完成) | 否   |              |
| gradientColors | TEXT    | 渐变色配置(JSON字符串)   | 否   | UI展示用     |

 

 

 

 

表3-2  打卡记录表

| 字段名   | 类型    | 描述          | 主键 | 备注         |
| -------- | ------- | ------------- | ---- | ------------ |
| id       | TEXT    | 记录ID(UUID)  | 是   | 分布式同步键 |
| planId   | TEXT    | 关联计划ID    | 否   | 外键         |
| date     | INTEGER | 打卡时间戳    | 否   | 用于排序     |
| duration | INTEGER | 运动时长(分)  | 否   |              |
| calories | INTEGER | 消耗卡路里    | 否   |              |
| mood     | INTEGER | 心情指数(1-5) | 否   |              |

 

表3-3  社交帖子表

| 字段名       | 类型    | 描述                     | 主键 | 备注         |
| ------------ | ------- | ------------------------ | ---- | ------------ |
| id           | TEXT    | 帖子ID(UUID)             | 是   | 分布式同步键 |
| content      | TEXT    | 正文内容                 | 否   |              |
| images       | TEXT    | 图片路径列表(JSON字符串) | 否   | 存文件名     |
| likes        | INTEGER | 点赞数                   | 否   |              |
| isBookmarked | INTEGER | 是否收藏(0/1)            | 否   |              |

 

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps15.jpg) 

图3-9  数据库E-R图

为了实现多端数据一致，上述三个核心表（plans, plan_records, posts）在初始化时均被标记为分布式表。系统采用全量同步加增量更新的策略，依托HarmonyOS底层DDS服务。当设备B首次加入网络并启动应用时，会自动从设备A拉取所有分布式表的存量数据。当设备A插入一条新记录（如完成打卡），DDS会生成一个Diff包，通过软总线推送到设备B。冲突解决采用最后写入胜出的时间戳策略。即如果两端同时修改同一条记录，以时间戳较晚的为准，确保数据最终一致性。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps16.jpg) 

图3-10  分布式表配置图

 

 



# 第4章  系统详细设计与实现

 

## 4.1  开发环境搭建与工程结构解析

系统使用DevEco Studio 6.0.1 Release作为集成开发环境（IDE）。该IDE基于IntelliJ IDEA构建，提供了代码智能补全、实时预览、分布式调试等强大功能。SDK版本选择API 12 (HarmonyOS 5.1/6.0)，并采用Stage模型。Stage模型是HarmonyOS主推的新一代应用模型，相比于FA模型，它在逻辑与UI分离、多窗口支持、组件化开发方面有显著优势[15]。

工程采用Monorepo结构管理，通过hvigor构建工具进行依赖管理和编译打包。entry是默认入口（本工程未使用，改用products结构）。common是公共模块，被其他所有模块依赖。src/main/ets/db存放数据库相关代码（RdbManager.ets），src/main/ets/utils存放工具类（BreakpointSystem.ets, Logger.ets），src/main/ets/components存放通用组件（TitleBar.ets）。features是业务特性模块。social实现社交功能，plan实现计划功能。products是产品形态层。phone是手机端入口，配置config.json适配手机。tablet是平板端入口，配置config.json适配平板。这种结构清晰地隔离了基础能力、业务特性和产品形态，便于代码复用和模块化维护。

## 4.2  多端适配UI实现策略

为了适配手机（窄屏）和平板（宽屏），系统并未为每个设备写两套代码，而是封装了BreakpointSystem工具类。它利用mediaQuery模块监听屏幕宽度的变化，定义了三个断点状态。sm (small)的范围是320vp <= width < 600vp，主要对应手机竖屏。md (medium)的范围是600vp <= width < 840vp，对应折叠屏或平板竖屏。lg (large)的范围是width >= 840vp，对应平板横屏。在页面的build()方法中，通过@StorageProp('currentBreakpoint')动态获取当前设备的断点状态。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps17.jpg) 

图4-1  BreakpointSystem断点系统实现

在具体页面布局中，广泛使用了GridRow和GridCol组件。例如在SocialPage的帖子列表中，在手机（sm）上，每行显示1列（单列流）。在折叠屏（md）上，每行显示2列。在平板（lg）上，每行显示3列。这种声明式的布局方式，使得同一套代码能够完美适配所有屏幕尺寸，无需编写大量的if-else判断。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps18.jpg) 

图4-2  GridRow栅格布局实现

在导航交互的差异化适配方面，手机端实现BottomNavBar组件，包含首页、计划、圈子、我的四个Tab，固定在屏幕底部，符合单手拇指操作习惯。平板端实现SideNavBar组件，将同样的四个Tab垂直排列，固定在屏幕左侧，宽度自适应。两者通过条件渲染（Conditional Rendering）在Index.ets入口页进行切换，但共享同一套路由逻辑（Router），确保了导航状态的一致性。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps19.jpg) 

图4-3  手机端底部导航栏设计图

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps20.jpg) 

图4-4  平板端侧边导航栏设计图

 

## 4.3  核心业务功能实现

### **4.3.1  首页活动圆环实现**

首页的ActivityRings组件是实现的难点之一。为了保证流畅的动画效果和自定义的圆角样式，采用了Canvas画布组件。实现逻辑方面，组件接收stepCount (步数), duration (时长), calories (消耗)三个@Prop。在onDraw回调中，使用RenderingContext2D进行绘制。根据Canvas的宽高计算圆心坐标和半径。三个圆环半径依次递减。先调用arc()接口绘制灰色的背景圆环（底色）。再根据currentValue / targetValue计算弧度，调用arc()绘制彩色的前景进度圆环。设置lineCap = 'round'实现圆角端点效果。设置strokeStyle为渐变色对象（CanvasGradient），实现精美的视觉效果。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps21.jpg) 

图4-5  ActivityRings活动圆环实现

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps22.jpg) 

图4-6  活动圆环效果图

### **4.3.2  运动打卡与智能监测**

PlanExecuteDialog是核心的交互组件，承载了运动中的所有逻辑。组件挂载（aboutToAppear）后，启动setInterval定时器，每秒更新timerSeconds状态变量。根据当前秒数和心率算法（模拟正弦波动），实时更新currentHeartRate和currentCalories，给用户以实时反馈。系统集成了智能AI监测算法，在运动过程中实时分析用户的心率变化、运动强度等关键指标。当检测到心率异常升高或运动强度超出安全范围时，AI算法会自动发出预警提示，提醒用户适当调整运动节奏或暂停休息。训练结束时，用户点击完成，调用PlanRepository.clockIn()方法。该方法首先构建一个PlanRecord对象，包含当前时间戳、时长、消耗等信息，插入plan_records表。然后读取plans表中对应计划的当前进度，计算新的进度值（如 +5%），并更新数据库。由于这两个表都被设置为分布式表，任何一端的修改都会立即写入本地 RDB，并触发底层的 DFX 同步机制。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps23.jpg) 

图4-7  运动打卡逻辑实现

 

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps24.jpg) 

图4-8  运动打卡界面效果图

### **4.3.3  社交功能与智能AI对话**

社交页面展示图文混排的瀑布流内容。为了支持跨端查看图片，系统实现了DistributedFileUtil工具类。图片上传方面，当用户在手机端选择相册图片发布动态时，这些图片默认存储在应用的沙箱目录中（/data/storage/.../temp），其他设备无法访问。handlePublish方法会调用copyToDistributedDir()，将沙箱图片复制到应用的分布式文件目录（distributedFilesDir）。图片加载方面，数据库中仅存储图片的文件名（如img_123.jpg）。在渲染PostCard时，系统会根据文件名拼接本地的分布式路径前缀。这样，当平板端同步到这条帖子数据后，就能通过相同的文件名，在本地的分布式目录中找到并加载这张图片，实现了一端上传，多端可见的效果。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps25.jpg) 

图4-9  社交论坛效果图

系统创新性地集成了智能AI对话功能，采用了基于OpenClaw理念的智能体架构。用户可以在应用中通过自然语言与AI智能体进行交互，实现智能化的操作体验。例如，当用户说"帮我制定一个减脂计划"时，AI智能体会通过自然语言处理技术理解用户的意图，自动调用PlanRepository的创建计划接口，根据用户的BMI、年龄、性别等个人信息，智能生成一个合适的减脂运动计划。当用户说"发布一条动态，说今天完成了5公里跑步"时，AI智能体会自动解析用户的需求，调用SocialRepository的发布接口，创建一条包含用户运动成果的社交帖子。这种基于自然语言的交互方式，极大地降低了用户的学习成本，提升了使用的便捷性和智能化水平。系统通过内置的意图识别模块和任务调度引擎，能够准确理解用户的各种指令，并自动调用相应的业务逻辑完成操作，实现了真正的智能体驱动的人机交互体验。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps26.jpg) 

图4-10  智能对话效果图

### **4.3.4  智能健康报告生成**

系统集成了基于DeepSeek大模型的智能健康报告生成功能。用户在个人中心页面点击"周度健康报告"时，系统会从plan_records表聚合本周运动统计数据（总时长、总卡路里、完成次数），同时从health_metrics表获取7天健康评分快照，计算健康趋势（上升/下降/持平）。将这些数据作为上下文输入DeepSeek API，生成100字以内的个性化周报，包含鼓励性评价和下周运动建议。报告内容通过WeeklyReportDialog对话框展示，支持长文本滚动显示，为用户提供科学的健康分析和改进建议。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps27.jpg) 

图4-11  运动周报效果图

### **4.3.5  后台通知服务**

系统设计了完整的后台通知服务体系，支持多种通知类型和定时提醒功能。在通知渠道管理方面，系统初始化时创建三个通知渠道：运动进行中（高优先级，有震动）、社交互动（默认优先级，标准提示音）、日报/营销（低优先级，无声）。在通知发布方面，系统支持普通文本通知、长文本通知（用于AI日报）、多行文本通知（用于社交列表）三种类型，满足不同场景需求。在定时提醒方面，系统利用ReminderAgent实现每日固定时间推送功能，通过publishDailyReminder方法设置每日7:00推送AI健康晨报，用户点击通知可直接进入应用查看详情。通知权限在PhoneAbility的onWindowStageCreate生命周期中请求，确保应用启动时通知渠道已就绪。

 

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps28.jpg) 

图4-12  后台服务通知效果图

## 4.4  分布式协同功能深度实现

### **4.4.1  分布式数据库同步**

在RdbManager.ets初始化阶段，系统显式调用了setDistributedTables方法。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps29.jpg) 

图4-13  数据变更监听实现

这行代码告诉系统，这四张表的数据需要在组网设备间自动同步。为了让 UI 能够实时响应数据变化，PlanRepository 和 SocialRepository 中注册了store.on('dataChange')监听器。当设备A修改了数据，设备B的底层RDB会收到同步数据，触发dataChange回调。回调函数中调用this.refreshData()方法，重新查询数据库并更新@State变量，从而触发UI的自动刷新。整个过程无需用户手动刷新，实现了真正的实时协同。

### **4.4.2  跨端接续体验**

为了实现无缝接续，系统在SocialPage引入了DistributedObjectUtil。会话定义方面，定义一个分布式对象distributedSession，包含属性currentPostId和scrollTop。状态写入方面，手机端打开详情页时，自动将当前帖子的ID写入distributedSession.currentPostId。状态监听方面，平板端在aboutToAppear生命周期中，监听该分布式对象的change事件。意图判断方面，当检测到currentPostId发生变化，且变更来源不是本机（通过distributedSession.sourceDeviceId判断）时，平板端判断这是一次潜在的接续请求。交互确认方面，平板弹出对话框：检测到您在Phone上正在浏览帖子，是否继续阅读？。状态恢复方面，用户点击确认后，平板根据同步过来的currentPostId，自动跳转至帖子A的详情页，完成了体验的无缝流转。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps30.jpg) 

图4-14  跨端接续流程图

 

### **4.4.3  分布式文件共享**

HarmonyOS的分布式文件系统（DFS）提供了一个跨设备共享的虚拟目录。写入侧是context.distributedFilesDir，将文件写入此目录，系统会自动将其同步到组网内其他设备的对应目录下。读取侧是其他设备访问自己的context.distributedFilesDir，即可看到相同的文件。系统在DistributedFileUtil中封装了copyToDistributed(uri: string)方法，利用fs.copyFile接口，将用户选取的图片（通常在cache或files目录）复制到distributedFilesDir。这解决了传统数据库同步方案中无法同步大文件（图片、视频）的问题。

###  



# 第5章  系统测试与分析

 

## 5.1  测试环境与策略

为了全面验证系统的功能和性能，本次测试搭建了真实的分布式硬件环境。硬件环境包括手机（HUAWEI Mate 60 Pro, HarmonyOS 6.0, Kirin 9000S, 12GB RAM）、平板（HUAWEI MatePad Pro 13.2, HarmonyOS 6.0, Kirin 9000S, 12GB RAM）、路由器（HUAWEI WiFi AX3 Pro, 支持Wi-Fi 6+）。软件环境是DevEco Studio 6.0.1 Release。测试工具包括DevEco Studio Profiler（用于性能分析，包括CPU, Memory, Network）、SmartPerf（用于帧率（FPS）测试）、adb shell（用于日志抓取和命令执行）。测试策略采用黑盒测试为主，结合部分自动化脚本进行压力测试。重点关注多端协同场景下的数据一致性和同步延迟。

## 5.2  功能测试用例与结果

对系统的主要功能模块进行了详细的测试用例设计与执行。在运动计划创建新计划测试中，在手机端创建晨跑计划，设置每天30分钟，预期手机端列表显示新计划，平板端列表自动同步显示，实际结果与预期一致，测试通过。在运动计划执行打卡测试中，在手机端完成一次打卡，消耗200千卡，预期手机端进度更新，生成记录，平板端运动记录中可见该条记录，实际结果与预期一致，测试通过。在社交论坛跨端接续测试中，手机打开帖子详情，保持阅读状态，预期平板端自动弹出接续提示框，点击后跳转至同一帖子，实际平板成功弹窗并跳转，测试通过。在社交论坛图片同步测试中，手机发布带图动态，图片来自相册，预期平板端能刷出该动态，且图片加载正常，无裂图，实际显示准确，图片清晰，测试通过。在个人中心历史记录查询测试中，查看运动记录列表，预期能准确显示所有日期的运动明细，不仅限于已完成计划，实际显示准确，时间排序正确，测试通过。在UI适配旋转屏幕测试中，在平板端旋转屏幕（横屏->竖屏），预期布局从三列自动变为两列，侧边栏自动收起，实际响应迅速，布局无错乱，测试通过。

 

 

表5-1  测试用例及结果表

| 模块     | 测试项       | 操作步骤                               | 预期结果                                                 | 实际结果                 | 结论 |
| -------- | ------------ | -------------------------------------- | -------------------------------------------------------- | ------------------------ | ---- |
| 运动计划 | 创建新计划   | 在手机端创建"晨跑计划"，设置每天30分钟 | 手机端列表显示新计划，平板端列表自动同步显示             | 与预期一致               | 通过 |
| 运动计划 | 执行打卡     | 在手机端完成一次打卡，消耗200千卡      | 手机端进度更新，生成记录；平板端"运动记录"中可见该条记录 | 与预期一致               | 通过 |
| 社交论坛 | 跨端接续     | 手机打开帖子详情，保持阅读状态         | 平板端自动弹出接续提示框，点击后跳转至同一帖子           | 平板成功弹窗并跳转       | 通过 |
| 社交论坛 | 图片同步     | 手机发布带图动态，图片来自相册         | 平板端能刷出该动态，且图片加载正常，无裂图               | 显示准确，图片清晰       | 通过 |
| 个人中心 | 历史记录查询 | 查看运动记录列表                       | 能准确显示所有日期的运动明细，不仅限于已完成计划         | 显示准确，时间排序正确   | 通过 |
| UI适配   | 旋转屏幕     | 在平板端旋转屏幕（横屏->竖屏）         | 布局从三列自动变为两列，侧边栏自动收起                   | 响应迅速，布局无错乱     | 通过 |
| 健康报告 | 周报生成     | 点击"周度健康报告"按钮                 | 生成包含本周运动数据和健康趋势的个性化报告               | 报告内容准确，建议合理   | 通过 |
| 通知服务 | 晨报推送     | 设置每日7:00推送，等待触发             | 系统准时推送AI健康晨报通知                               | 推送准时，内容完整       | 通过 |
| 通知服务 | 运动通知     | 完成运动打卡                           | 收到运动打卡成功通知                                     | 通知正常显示，震动生效   | 通过 |
| 通知服务 | 社交通知     | 收到点赞或评论                         | 收到社交互动通知                                         | 通知正常显示，提示音生效 | 通过 |

## 5.3  性能与稳定性测试分析

在稳定的Wi-Fi局域网与统一华为账号环境下，测试了从一端写入数据到另一端UI刷新完成的时间。测试方法是在手机端点击完成打卡按钮的同时记录时间戳T1，在平板端监听到数据变化并刷新UI完成时记录时间戳T2，延迟等于T2减T1。经过50次测试取平均值，文本数据（计划/记录）同步延迟平均150ms，图片数据（1MB）同步延迟平均800ms。这一数据表明，基于RDB的分布式同步能够满足用户对实时性的要求，几乎感知不到文本数据的延迟。图片数据虽然稍慢，但在可接受范围内。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps31.jpg) 

图5-1  分布式同步延迟测试结果图

使用SmartPerf监控滑动列表时的帧率。Phone端首页滑动平均帧率59.5 fps，掉帧率小于1%。Tablet端瀑布流滑动平均帧率58.8 fps。得益于ArkUI的LazyForEach懒加载机制和RenderNode渲染优化，即使在加载大量图文卡片时，系统依然保持了丝滑的流畅度。

在内存占用与功耗分析方面，应用后台驻留时，内存占用约85MB。高负载场景（如同时打开大图和进行数据同步）下，峰值内存占用约210MB，无内存泄漏现象。连续运行1小时（混合场景），手机电量消耗约8%，处于优秀水平。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps32.jpg)图5-2  FPS帧率与内存占用测试结果图

## 5.4  兼容性与适配测试

验证了系统在不同分辨率（360dp ~ 800dp）和不同屏幕方向下的布局表现。手机竖屏布局紧凑，无溢出。平板横屏分栏布局生效，空间利用率高。折叠屏展开态（模拟）自动切换至中等屏幕布局，展示效果良好。确认栅格布局和响应式组件均能正常工作，无UI错位现象。

![img](file:///C:\Users\XingDong\AppData\Local\Temp\ksohtml8716\wps33.jpg) 

图5-3  不同设备尺寸适配效果图

 



# 第6章  系统测试与分析

 

## 6.1  测试环境与策略

本文基于HarmonyOS平台，成功设计并实现了一款具备多端协同能力的健康监测系统——HMHealthy。本文的主要研究成果和贡献总结如下。

在架构创新方面，构建了基于ArkTS的高性能、多端自适应UI架构。通过断点系统和响应式布局，成功实现了一套代码适配手机和平板两种形态，显著降低了开发成本，验证了HarmonyOS一次开发，多端部署理念的可行性。在数据闭环方面，实现了基于RelationalStore的本地与分布式数据管理闭环。通过精心的数据库设计，解决了多设备间健康数据孤岛问题，确保了用户数据的完整性和一致性。在体验升级方面，创新应用分布式对象和分布式文件技术，实现了跨设备的任务接续和资源共享。解决了传统应用在多设备切换时体验中断的难题，提升了用户跨设备使用的连续性体验，展现了HarmonyOS生态的独特优势。在工程实践方面，系统代码结构规范，模块化程度高，不仅实现了预期的业务功能，还在性能、稳定性和功耗方面达到了商用级应用的标准。在智能服务方面，实现了基于AI的健康报告生成和定时提醒功能，通过DeepSeek大模型生成个性化周报，利用ReminderAgent实现每日晨报推送，为用户提供主动式健康管理服务。

## 6.2  存在不足与改进方向

受限于开发时间和实验条件，系统仍存在以下改进空间，这也是后续研究的方向。

在真实传感器接入方面，目前系统的心率、卡路里等数据均为算法模拟生成。未来计划接入真实的智能穿戴设备（如华为Watch GT系列）的传感器SDK，获取用户的真实生理体征数据，使监测结果更具医学参考价值。在AI能力增强方面，当前的AI助手仅为基于规则的简单对话演示。未来可接入盘古大模型等云端AI能力，基于用户的历史健康数据和运动习惯，生成更精准、更个性化的运动建议和饮食方案。当前健康报告生成基于本周运动数据和健康趋势，未来可引入更多维度的健康指标（如睡眠质量、营养摄入、压力水平），结合用户个人档案（年龄、性别、BMI），生成更全面、更精准的健康分析报告。在通知服务优化方面，当前定时提醒功能较为简单，未来可根据用户的运动习惯和健康目标，实现智能化的提醒策略，如根据天气情况调整晨报推送时间，根据运动完成情况动态调整提醒频率。在云端备份与广域网同步方面，目前的分布式同步依赖于局域网环境。未来可结合华为云空间服务（CloudKit），实现广域网环境下的数据备份与恢复，确保用户在更换设备或跨网络环境时，数据依然安全可用。在安全性提升方面，目前系统在设备认证和数据加密方面主要依赖系统底层能力。未来可在应用层增加生物识别（指纹、人脸）认证，进一步保护用户的健康隐私数据。

 



# 致谢

 

(谢谢大家的支持)

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

 

# 参考文献

 

[1] 健康中国行动推进委员会。健康中国行动（2019—2030 年）[Z]. 2019.

[2] 李悦，张敏。智能健康管理 APP 的多端协同技术研究 [J]. 信息技术与信息化，2022 (08): 187-189.

[3][5] 刘佳，周明。多端协同场景下分布式数据同步机制研究 [J]. 计算机应用与软件，2022, 39 (09): 231-236.

[4] 王浩，刘颖. HarmonyOS 分布式软总线技术原理与应用 [J]. 通信技术，2024, 57 (01): 89-96.

[6][15] 华为技术有限公司. HarmonyOS 开发者文档 [EB/OL]. https://developer.huawei.com/consumer/cn/doc/harmonyos-references/development-intro-api, 2026.

[7] 华为技术有限公司. HarmonyOS 微内核技术解析 [EB/OL]. https://developer.huawei.com/consumer/cn/blog/topic/03195046901891071, 2026.

[8] 华为鸿蒙团队. ArkUI 声明式 UI 框架开发指南 [EB/OL]. https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkui, 2026.

[9] 华为技术有限公司. HarmonyOS 分布式软总线技术白皮书 [EB/OL]. https://developer.huawei.com/consumer/cn/blog/topic/03195341206460087, 2026.

[10] 张宇，赵明。基于 SQLite 的移动端本地数据持久化优化方案 [J]. 软件导刊，2023, 22 (05): 145-149.

[11] 赵阳，孙丽。人工智能在健康数据监测与分析中的应用 [J]. 中国数字医学，2023, 18 (07): 78-82.

[12] 周健，吴迪. MVVM 架构在 HarmonyOS 应用开发中的实践 [J]. 信息与电脑 (理论版), 2024, 36 (02): 67-70.

[13] 华为开发者联盟. RelationalStore 分布式数据库开发指南 [EB/OL]. https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-data-relationalstore, 2026.

[14] 钱程，方芳。可穿戴设备健康数据采集与多端同步技术 [J]. 物联网技术，2022, 12 (11): 67-70.