%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  シミュレーションデータ入力用 (MKS単位系）
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
addpath('./../common')

% シミュレーション時間と刻み
simParam.dt = 0.01;
simParam.endTime = 10;

% Simulink上でのplot周期
simParam.animeInterval = 0.1;

% 着陸機構の脚数指定
N = 4;

% DEMパラメタ指定
% DEMを使うためには、先に terrain_generator を実行すること
range_X_m = [-3, 3];            %[m] DEM range X
range_Y_m = [-3, 3];            %[m] DEM range Y
Local_grid_resolution = 0.1;    %[m] 細かい凸凹の分解能
Global_grid_resolution = 1.0;   %[m] 大きい凹凸の分解能
Local_Ra = 0.01;                 % 細かい凸凹の表面粗さ
Global_Ra = 0.03;                % 大きい凹凸の表面粗さ
X_slope_deg = 10;
Y_slope_deg = 0;

% 地面の凸凹は、Local_Ra と Global_Ra の足し合せ
[Z, X, Y] = terrain_generator...
    (range_X_m, range_Y_m, Local_grid_resolution, Global_grid_resolution, ...
    X_slope_deg, Y_slope_deg, Local_Ra, Global_Ra);
if exist('Z','var')
    DEM_X=X;
    DEM_Y=Y;
    DEM_Z=Z;
    Rough_Flag = 1;
else
    Rough_Flag = 0;
end

% 地面の動摩擦係数
mud = 0.8;

% 重力加速度
g=1.622;%9.80/6.;%  Lunar
%g=3.71;% Mars

% 機体パラメタ
%Ma=350;        %剛体Ａの質量（機体）
Ma=180;         %SLIMクラスの想定
Jaxx=20;         %SLIMクラスの想定，Body(剛体A)が均質立方体(2Dで正方形)と仮定して計算
Jayy=20;
Jazz=25;
Ja = [Jaxx,   0,   0 ;...
         0, Jayy,   0 ;...
         0,   0, Jazz ];
% ↑Jaxyなどの慣性乗積はゼロにしているが、機体が対象形状でなければ定義する必要がある。

Mf_Total=20; %フットパッドなどもろもろ質量（慣性モーメントは機体側にインクルードして考えるモデルなので、慣性モーメントは不要）
%【重要】Mfは脚の本数分をまとめた値 (次行で割り算して、各脚質量に変換)
Mf = Mf_Total/N;

% 着陸脚先端位置のパラメタ
% 機体重心座標からの位置で指定
r = 0.35  * sqrt(2);     % 機体中心からの半径r [m]
w = r * 2 * sqrt(2);    % x軸方向の位置[m]
h = 0.45  * 2;           % z軸方向の位置(機体剛体重心からの距離)[m]
rf = 0.6  * sqrt(2);
% rf = 0.35*1.4142;

%サスペンションバネダンパ係数定義<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
K_total_nom = 4000;
C_total_nom = 1400;
KS = K_total_nom / N;
CS = C_total_nom / N;


% -------------------------------------------------------------------------
%  機体の初期状態設定
% -------------------------------------------------------------------------
Vx= 0;%1.0;%3.660;
Vy= 0;%1.0;%3.660;
Vz= 0;%1.0;%3.660;
Voa =[Vx;Vy;Vz];
%初期位置
Roax=0.0;%                   剛体ＡのX方向初期位置
Roay=0.0;%                   剛体ＡのY方向初期位置
Roaz=3.50;%                   剛体ＡのZ方向初期位置
Roa = [Roax; Roay; Roaz];

%初期姿勢（オイラー角　ZXZ）
% Thoa = [5; 12; 45]*(pi/180);
%Thoa = [0; 0; 0]*(pi/180);
Thoa = [0; 0; 0.0]*(pi/180);
Coa = Ang2C(Thoa);
Eoa = CtoE(Coa);

%初期角速度
Omoa = [0; 0; 0];
% Omoa = [3;3;3];
% -------------------------------------------------------------------------



% 計算用の変数　（変更必要なし）
dx=[1;0;0];%        定数（Ｘ座標値を取り出したり、Ｘ座標値を組み込んだりすることに利用）
dy=[0;1;0];%        定数（Ｙ座標値を取り出したり、Ｙ座標値を組み込んだりすることに利用）
dz=[0;0;1];%        定数（Z座標値を取り出したり、Z座標値を組み込んだりすることに利用）



%慣性逆行列の作成 (計算用)
invMa=1/Ma;
invMf=1/Mf;
invJax = 1/Jaxx;
invJay = 1/Jayy;
invJaz = 1/Jazz;

invM = diag([invMa, invMa, invMa,...
               invJax, invJay, invJaz,...
                 invMf*(ones( 1, 3*N))]);


% 空配列
RAai = zeros(3,N);
RAai2 = zeros(3,N);
RAaj = zeros(3,N);
NL_i = zeros(1,N);
si = zeros(3,N);
RAij = zeros(3,N);
eRAij = zeros(3,N);
nAi = zeros(3,N);
mAi = zeros(3,N);


for i=1:1:N
    %脚付け根位置（A座標系）
    RAai(:,i)=[r*cos((i-1)*2*pi/N); r*sin((i-1)*2*pi/N); -h/2];
    %肩位置
    RAai2(:,i)=[r*cos((i-1)*2*pi/N); r*sin((i-1)*2*pi/N); h/2];
    %脚フットパッド位置（A座標で見る）初期値
    %取付位置iからフットパッドjへのベクトル←重心からの間違い！
    RAaj(:,i) = [rf*cos((i-1)*2*pi/N); rf*sin((i-1)*2*pi/N); -1.20];
    %脚バネ初期長さ（スカラ）
    NL_i(i)=sqrt((RAaj(:,i)-RAai(:,i))'*(RAaj(:,i)-RAai(:,i)));
    si(:,i) = RAaj(:,i) - RAai(:,i);
    RAij(:,i) = RAaj(:,i) - RAai(:,i)  ;
    eRAij(:,i) = RAij(:,i)/sqrt(RAij(:,i)'*RAij(:,i)); 
    nAi(:,i) = RAai(:,i) - (RAai(:,i)' * eRAij(:,i)) * eRAij(:,i); 
    mAi(:,i) = SimpleRot2C(RAij(:,i), pi/2) * nAi(:,i);
end

d0i = NL_i;
CL_i = NL_i;





%地面バネダンパ係数定義<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
% KT=10e3;%200000;%75000                           地面のバネ定数
% CT=1e3;%500;%1000;%50000;%      3500                          地面のダンピング係数
KT=100e3;
%CT=0.1e3;
CT=1e3;
%地面摩擦係数定義<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
% mus=0.95;
% mud=0.8;
%%%地面関数用　定数定義<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
% n_slope_pre = [0;tan(-Slope*pi/180);1];
Slope=5;
n_slope_pre = [tan(-Slope*pi/180);0;1];
n_slope = n_slope_pre/norm(n_slope_pre);
z0_slope = 0.0;

assignin('base', 'n_slope', n_slope);
assignin('base', 'z0_slope', z0_slope);

%CS/2/sqrt(Ma*KS)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%その他いろいろ
ALPHA=200;%                            Baumgarte安定化の係数
BETA=1000;%                            Baumgarte安定化の係数　←どうやってこの値を決めるか？？？

for i=1:1:N
    bEi(i) = 0;
    DbEi(i) = 0;
end



%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  第二段階
%  初期処理
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%
ROoi=zeros(3,N);
ROoj=zeros(3,N);
ROij=zeros(3,N);
VOoj=zeros(3,N);
VOoi=zeros(3,N);
for i=1:1:N
    %脚取付け位置へのベクトル（O座標系）
    ROoi(:,i) = Roa + Coa*RAai(:,i);%世界座標へ
    %フットパッドへのベクトル（O座標系）
    ROoj(:,i) = Roa + Coa*RAaj(:,i);%世界座標へ
    %脚取付位置とフットパッドの相対ベクトル（O座標系）
    ROij(:,i) = ROoj(:,i)-ROoi(:,i);
    %フットパッドの速度O座標系）
    VOoj(:,i)  = DbEi(:,i)*ROij(:,i)/sqrt(ROij(:,i)'*ROij(:,i))+Voa-Coa*TILDE(RAaj(:,i))*Omoa;
    %脚取付位置の速度ベクトル（O座標系）
    VOoi(:,i)  = Voa - Coa*TILDE(RAai(:,i))*Omoa;
end

%拘束条件用，機体座標系でのn,mベクトル作成
for i=1:1:N
    RAij(:,i) = RAaj(:,i) - RAai(:,i)  ;
    eRAij(:,i) = RAij(:,i)/sqrt(RAij(:,i)'*RAij(:,i)); 
    nAi(:,i) = RAai(:,i) - (RAai(:,i)' * eRAij(:,i)) * eRAij(:,i); 
    mAi(:,i) = SimpleRot2C(RAij(:,i), pi/2) * nAi(:,i);
end
norm(RAij(:,1))

%%% ODE解求の初期状態ベクトル
YINITIAL = [Roa;Eoa;ROoj(:) ; Voa;Omoa;VOoi(:)];
%YINITIAL=[Roa;Eoa;Rob;Roc;Rod;Roe;  Voa;Omoa;Vob;Voc;Vod;Voe]%状態変数初期値
%
assignin('base',  'YINITIAL', YINITIAL);
% size(YINITIAL)

invMa=1/Ma;%                         質量の逆数を準備
invJa=inv(Ja);%                         慣性モーメントの逆数を準備
%


%==========================================================================
%   Initialize param struct for EOM__Terescopic_Lander_N_Legs_HD
%==========================================================================

param.N        = N;
param.g        = g;
param.Ma       = Ma;
param.Ja       = Ja;
param.Mf       = Mf;

param.invM     = invM;

param.NL_i     = NL_i;

param.KS       = KS;
param.CS       = CS;
param.KT       = KT;
param.CT       = CT;


param.ALPHA    = ALPHA;
param.BETA     = BETA;

param.dx       = dx;
param.dy       = dy;
param.dz       = dz;



param.RAai     = RAai;
param.RAai2    = RAai2;
param.RAaj     = RAaj;
param.RAij     = RAij;
param.nAi      = nAi;
param.mAi      = mAi;

param.mud      = mud;


param.n_slope  = n_slope;
param.z0_slope = z0_slope;

param.si       = si;
param.CL_i     = CL_i;


param.DEM_Z    = Z;
param.DEM_X    = X;
param.DEM_Y    = Y;
param.Rough_Flag = Rough_Flag;
