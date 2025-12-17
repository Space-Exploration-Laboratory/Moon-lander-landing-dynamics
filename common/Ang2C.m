function [ C ] = Ang2C( a )
%Ang2C オイラー角から方向余弦行列へZ'X'Z'で変換
% (c) Takao Maeda 2014-2015

% C = angle2dcm(a(1), a(2), a(3), 'ZXZ')';

c1 = cos(a(1));
c2 = cos(a(2));
c3 = cos(a(3));
s1 = sin(a(1));
s2 = sin(a(2));
s3 = sin(a(3));
% 
C = [c1*c3 - s1*c2*s3,  -c1*s3-s1*c2*c3,  s1*s2;...
     s1*c3+c1*c2*s3, -s1*s3+c1*c2*c3, -c1*s2;...
     s2*s3, s2*c3, c2];
% 
% C2 = [c2, c1*s2, s1*s2;...
%       -s2*c3, c1*c2*c3-s1*s3, s1*c2*c3+c1*s3;...
%       s2*s3, -c1*c2*s3-s1*c3, -s1*c2*s3+c1*c3]
      

end

