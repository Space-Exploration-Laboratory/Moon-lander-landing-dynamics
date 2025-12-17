% Terrain DEM generator v2.0→v2.1
% (c) Takao Maeda, 2013-2015.
% 2015,April,24 atan-->tan　深刻な間違い訂正　V_XY_Slope生成部 v2.1
function [DEM, X, Y]  = terrain_generator(range_X_m, range_Y_m, Local_grid_resolution, Global_grid_resolution, X_slope_deg, Y_slope_deg, Local_Ra, Global_Ra)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%	range_X_m, range_Y_m : DEMの縦横距離[m]
%   Local_grid_resolution : DEMの最小凹凸のメッシュサイズ[m]
%   Global_grid_resolution : DEMのマクロうねりサイズ[m]
%   X_slope_deg, Y_slope_deg : DEMのX, Y方向傾斜角[度]
%   Local_Ra : DEM最小凹凸の算術平均高さ
%   Global_Ra : DEMマクロ凹凸の算術平均高さ
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 
% Global_Ra : 地形全体の大域的な凹凸
% Local_Ra : 最小グリッド単位での凹凸
rand('twister', round(cputime));
% Xrange=[-17,17];
% Yrange=[-5,15];
Local_Amp = Local_Ra* 4;
Global_Amp = Global_Ra  * 4 ;
Xrange=range_X_m;
Yrange=range_Y_m;
Scale = 0.1;

%ここで，メッシュひとつ幅を出力
LocalMeshSizeX= (Xrange(2)-Xrange(1))/Local_grid_resolution
GlobalMeshSizeX=(Xrange(2)-Xrange(1))/Global_grid_resolution
LocalMeshSizeY= (Yrange(2)-Yrange(1))/Local_grid_resolution
GlobalMeshSizeY=(Yrange(2)-Yrange(1))/Global_grid_resolution

[X_Global_pre, Y_Global_pre] = meshgrid(linspace(Xrange(1),Xrange(2), GlobalMeshSizeX+1), linspace(Yrange(1),Yrange(2),  GlobalMeshSizeY+1));
[X_Local, Y_Local] = meshgrid(linspace(Xrange(1),Xrange(2),  LocalMeshSizeX+1), linspace(Yrange(1),Yrange(2),  LocalMeshSizeY+1));

V_Local = rand(size(X_Local,1), size(Y_Local,2))-0.5;
V_Global_pre = rand(size(X_Global_pre,1), size(Y_Global_pre,2))-0.5;
% 
V_Global=interp2(X_Global_pre,Y_Global_pre, V_Global_pre,    X_Local,Y_Local,'spline');
% V_Global=interp2(X_Global_pre,Y_Global_pre, V_Global_pre,    X_Local,Y_Local,'nearest');
% V_Global=interp2(X_Global_pre,Y_Global_pre, V_Global_pre,    X_Local,Y_Local,'cubic');
% 
% figure(1)
% surf(X_Local, Y_Local,V_Local);
% figure(2)
% surf(X_Global_pre, Y_Global_pre, V_Global_pre);
% 
% Xtrue = XS * Scale;
% Ytrue = YS * Scale;

V_XY_Slope = X_Local * tan(X_slope_deg *pi/180) + Y_Local * tan(Y_slope_deg *pi/180);
%↑ここ傾きがatanで定義されていた間違いがあった．
Vout = V_Global * Global_Amp + V_Local * Local_Amp + V_XY_Slope;
figure(999)
surf(X_Local,  Y_Local,  Vout)
axis equal;
xlabel('x [m]');
ylabel('y [m]');
zlabel('z [m]');
% 
DEM = Vout;
X = X_Local;
Y = Y_Local;