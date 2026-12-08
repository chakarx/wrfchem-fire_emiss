# 5 火点源排放制作

这部分将介绍火点源（生物质燃烧排放）的制作过程。该排放基于 NCAR 的 FINN 模型制作。

> 教学示例的主目录为 `/home/student/wrfchem-course`。在自己的服务器上操作时，将此路径统一替换为实际课程目录，并在 5.4 中填写本机的 netCDF 库路径。

## 5.1 回到主目录，创建火点排放文件夹并进入

```bash
cd /home/student/wrfchem-course
mkdir fire_emiss
cd fire_emiss
```

## 5.2 将 FINN 源码压缩包复制到当前目录

```bash
cp /home/student/wrfchem-course/package/fire_emis.tgz ./
```

## 5.3 解压 FINN 压缩包

```bash
tar -xvf fire_emis.tgz
```

进入源码目录。

```bash
cd src
```

目录中可见以下 FINN 源文件和编译文件。

```text
attr_types.f90
fire_emis.f90
fire_file.f90
fire_srf_types.f90
fire_utils.f90
glb_utils.f90
Makefile
make_fire_emis
wrf_utils.f90
```

## 5.4 修改 make_fire_emis 第 29 行的 netCDF 库路径

```bash
vim make_fire_emis
```

找到搜索 netCDF 库的这一行。

```csh
foreach tst_dir (/usr/local /usr /opt)
```

将括号中的目录改为本机的 netCDF 安装目录。教学示例如下。

```csh
foreach tst_dir (/home/student/wrfchem-course/software/netcdf)
```

## 5.5 给 make_fire_emis 增加可执行权限

```bash
chmod +x make_fire_emis
```

## 5.6 生成可执行文件

```bash
./make_fire_emis
```

当屏幕出现以下信息时，即成功生成可执行文件 `fire_emis`。

```text
fire_emis build Ok
```

## 5.7 获取可执行文件的控制脚本 fire_emiss.inp

```bash
cp /home/student/wrfchem-course/case/fire_emiss.inp ./
```

## 5.8 修改控制脚本

```bash
vim fire_emiss.inp
```

## 火源相关input https://www.acom.ucar.edu/Data/fire/这个网站可以现在FINN.TXT文件，植被数据在同一页面底部找到 Gridding program - updated June 2020，勾选 fire_emis 和 vegetation data files 两项，然后在页底提交下载申请。
按下列内容设置控制文件。

```fortran
&control
 domains        = 2,
 fire_directory = '/home/student/wrfchem-course/data/finn_bb_data/',
 fire_filename  = 'GLOBAL_FINNv15_2016_MOZ4.txt',
 wrf_directory  = '/home/student/wrfchem-course/case/phy_wrfinput/',
 start_date     = '2016-10-02',
 end_date       = '2016-10-03',

 wrf2fire_map   = 'co -> CO',
                  'no -> NO',
                  'so2 -> SO2',
                  'co2 -> CO2',
                  'nh3 -> NH3',
                  'no2 -> NO2',
                  'ald -> GLYALD+CH3CHO+MACR',
                  'hcho -> 1.00*CH2O',
                  'ora2 -> 1.00*CH3COOH',
                  'hc3 -> 1.00*C3H8',
                  'hc5 -> 1.00*BIGALK',
                  'hc8 -> 1.00*BIGALK',
                  'eth -> 1.00*C2H6',
                  'ete -> 1.00*C2H4',
                  'olt -> 1.00*C3H6+1.00*MVK+0.50*BIGENE',
                  'oli -> 0.50*BIGENE',
                  'tol -> 0.75*TOLUENE',
                  'xyl -> 0.25*TOLUENE',
                  'ket -> 1.00*CH3COCH3+1.00*HYAC',
                  'macr -> 1.00*MACR',
                  'csl -> 1.00*CRESOL',
                  'iso -> 1.00*ISOP',
                  'lim -> 1.00*C10H16',
                  'oc -> OC;aerosol',
                  'bc -> BC;aerosol',
                  'pm25 -> PM25;aerosol',
                  'pm10 -> PM10;aerosol'
/
```

## 5.9 执行 FINN 程序

`wrfinput` 文件预先放在 `/home/student/wrfchem-course/case/phy_wrfinput/`，FINN 输入文件放在 `/home/student/wrfchem-course/data/finn_bb_data/`。执行过程中的相关输出写入 `run.log`。

```bash
./fire_emis < fire_emiss.inp > run.log
```

当目录下生成目标案例期间小时分辨率的 `wrffirechemi_*` 文件，即成功生成火点源排放。讲义案例耗时约 2 分钟，实际耗时因服务器而异。

```text
wrffirechemi_d01_2016-10-02_16:00:00    wrffirechemi_d01_2016-10-03_19:00:00
wrffirechemi_d01_2016-10-02_17:00:00    wrffirechemi_d01_2016-10-03_20:00:00
wrffirechemi_d01_2016-10-02_18:00:00    wrffirechemi_d01_2016-10-03_21:00:00
```

## 5.10 整合小时排放文件

回到 `fire_emiss` 主目录，创建存放合并后目标文件的目录。

```bash
cd /home/student/wrfchem-course/fire_emiss
mkdir fire_merge
cd fire_merge
```

将整合小时分辨率火点源排放文件 `wrffirechemi_d0*_*` 的 MATLAB 脚本复制到当前目录。

```bash
cp /home/student/wrfchem-course/case/fire_emis_combine.m ./
```

修改 `fire_emis_combine.m` 脚本。`rawpath` 为 5.9 输出的逐小时 `wrffirechemi*` 文件所在目录。

```bash
vim fire_emis_combine.m
```

```matlab
close all
clear all
clc

s_year = 2016;
s_month = 10;
s_day = 02;
e_year = 2016;
e_month = 10;
e_day = 03;
domains = 2;
rawpath = '/home/student/wrfchem-course/fire_emiss/src/';
```

以终端模式启动 Linux 版 MATLAB。讲义服务器使用以下命令。

```bash
matlab2
```

在 MATLAB 命令行输入 `fire_emis_combine` 运行脚本，结束后输入 `exit` 退出 MATLAB。

```matlab
fire_emis_combine
exit
```

当 `fire_merge` 下生成 `wrffirechemi_d01` 和 `wrffirechemi_d02` 时，即整合成功。

```text
fire_emis_combine.m    wrffirechemi_d01    wrffirechemi_d02
```

至此，完成火点源排放的制作。
