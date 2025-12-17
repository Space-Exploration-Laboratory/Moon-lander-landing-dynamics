%% Terrain force calcurate function
% DEMより地面反力を計算する
% (c) Takao Maeda, 2014-2015.
% 引数　位置ベクトル：R，速度ベクトル：V，地面ばね：K，地面ダンパ：C，地面動摩擦係数：mud, DEM：Z，DEMメッシュ：X,Y
%%
function [  FT ,Z     , Rn, Rt ,Vn, Vt, FTMu ] = ROUGH_TERRAIN_F_Z( R, V, K, C, mud, X, Y, Z)

% x = R(1);
% y = R(2);
  %↓入力するx,yがDEMの範囲内かどうかを確認　　←この判断はGetSurfNorm内でやっている（2015,04.17）
%if x>max(X(1,:)) || x<min(X(1,:)) || y>max(Y(:,1)) || y<min(Y(:,1))
    %disp('ERROR, OUT OF RANGE!!');%範囲外ならエラーメッセージと，ｚ軸単位ノルムを返す
%     FT = [0;0;0];
%     Rt = [0;0;0]; Vt = [0;0;0];
%     Rn = [0;0;1]; Vn = [0;0;1];
%     FTMu = [0;0;0];
%     zG=min(Z(:));
%     Z=[x;y;zG];
%     n=[0;0;1];
%else
 
%     [ n ,  zG ] = GetSurfNorm( X, Y, Z, x, y );
    [ n ,  zG ] = GetSurfNorm( X, Y, Z, R);
    Z = [R(1);R(2);zG];
% end

if R(3)<zG %z<zG  %接触時
    Rvert = R-Z; % Rvert : 表面から現在の位置ベクトルへのベクトル（鉛直）
    
    Rn = (Rvert'*n)*n;
    Vn = (V'*n)*n;
    
    FTC = -Vn *C;
    FTK = -Rn * K;

    Vt = V-Vn;
    Rt = R-Rn;
    if norm(Vt)<0.00001
        Vt=[NaN;NaN;NaN];
    end

    E_Vt = Vt/sqrt(Vt'*Vt);
    isnan(E_Vt);
    E_Vt(isnan(E_Vt))=0;
    
    FTMu= -mud * norm(FTC + FTK) * E_Vt ;
    
    
    
    FT =  FTK + FTC + FTMu;
    
% ↓↓ここをコメントインすると，地面上向きに運動するときに力を発生しない
% →つまり跳ね返りを小さくできるのだが，物理的意味づけが余り良くない
% しかし，ここがないと，ボデー角で跳ね返る場合，跳ねすぎる
%   →これはEOMファンクションファイル中で解決（対症療法的だが）
%☆;'*,_*-~★彡~^*,_.:;'`~☆;'*,_*-~★彡~^*,_.:;'`~☆;'*,_*-~★彡~^*,_.:;'`~
%     if V(3)>0.001
%         FT = FT*0.01;%[0;0;0];
%     end
%☆;'*,_*-~★彡~^*,_.:;'`~☆;'*,_*-~★彡~^*,_.:;'`~☆;'*,_*-~★彡~^*,_.:;'`~

else  %空中
    FT=[0;0;0];
    %for debug
    Rn=[0;0;0];
    Rt=[0;0;0];
    Vn=[0;0;0];
    Vt=[0;0;0];
    FTMu=[0;0;0];
end


end

