function [ C ] = SimpleRot2C( Lm, Phi )
% SimpleRot2C シンプルローテーションから回転行列（方向余弦行列）へ変換
% (c) Takao Maeda 2014
I3 = [1 0 0; 0 1 0; 0 0 1];

C = I3*cos(Phi) + TILDE(Lm) * sin(Phi) + Lm*Lm'*(1-cos(Phi));


end

