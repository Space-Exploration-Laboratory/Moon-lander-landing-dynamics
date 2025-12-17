%% Norm vector from DEM
% (c) Takao MAEDA, 2014-2015.
% DEMより任意の点(x,y) (interpでメッシュ点以外も可能)から，法線ベクトルを取得する
% 引数：Z＝DEM，X,Y＝DEMのXY刻み（いずれもmeshgridコマンドで作成された行列）
%%
function [ N ,  z_xy ] = GetSurfNorm( X, Y, Z, R  )
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%GetSurfNorm メッシュ状の標高マップから任意の点の法線ベクトルを得る
%   V 元の高さメッシュ
%   X Xメッシュ（meshgridで生成されたもの）
%   Y Yメッシュ（meshgridで生成されたもの）
%   ↑これらはベクトルでも可
%   中間点の法線ベクトルは周辺点平均より求める．
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ここから
x=R(1); y=R(2);
gridstep = (X(1,2) - X(1,1))/10;
z_xy = interp2(X,Y,Z,x,y);

if z_xy > R(3)
    %   ↓入力するx,yがDEMの範囲内かどうかを確認
    if x>max(X(1,:))-gridstep || x<min(X(1,:))+gridstep || y>max(Y(:,1))-gridstep || y<min(Y(:,1))+gridstep
        %disp('ERROR, OUT OF RANGE!!');%範囲外ならエラーメッセージと，ｚ軸単位ノルムを返す
        N = [0;0;1];
        z_xy = min(Z(:));
       %return;
    else

    % 範囲内なら法線ベクトル計算を開始


    % z_xy = interp2(X,Y,Z,x,y);% x,yにおけるZ高さ z(x,y)


    X_around_xy = [x-gridstep, x, x+gridstep;   x-gridstep, x, x+gridstep;   x-gridstep, x, x+gridstep];
    Y_around_xy = [y-gridstep, y-gridstep, y-gridstep;  y, y, y;  y+gridstep, y+gridstep, y+gridstep];
    Z_around_xy = interp2(X,Y,Z,  X_around_xy, Y_around_xy);
    %z_xy = Z_around_xy(2,2);

    [nx,ny,nz]=surfnorm(X_around_xy, Y_around_xy,Z_around_xy);
%     z_xy = Z_around_xy(2,2);
    %surfnorm(X_around_xy, Y_around_xy, Z_around_xy)
    N = [nx(2,2); ny(2,2); nz(2,2)];
        
    end
else
     N=[0;0;1];
     z_xy = min(Z(:));
end

