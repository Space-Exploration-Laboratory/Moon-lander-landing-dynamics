function [ E ] = CtoE( C )
%CtoE DCM to Eular parameter
%   方向余弦行列からオイラーパラメータを生成
%   赤本形式で書き出し（e0; e1; e2; e3）= (q4; q1; q2; q3)←紫本
%　参考文献　三菱スペースソフトウェア社 www.mss.co.jp/technology/report/pdf/19-08.pdf

%  ↓Aerospace Toolboxを使った場合
% q = dcm2quat(C');
% E=q';

dcm=C';
q = [sqrt(1 + dcm(1,1) - dcm(2,2) - dcm(3,3))*0.5;...
     sqrt(1 - dcm(1,1) + dcm(2,2) - dcm(3,3))*0.5;...
     sqrt(1 - dcm(1,1) - dcm(2,2) + dcm(3,3))*0.5;...
     sqrt(1 + dcm(1,1) + dcm(2,2) + dcm(3,3))*0.5];

[x, ix] = max(q);
switch ix
    case 1
        q([2 3 4]) = 0.25/q(1)*[dcm(1,2)+dcm(2,1); dcm(1,3)+dcm(3,1); dcm(2,3)-dcm(3,2)];
    case 2
        q([1 3 4]) = 0.25/q(2)*[dcm(1,2)+dcm(2,1); dcm(3,2)+dcm(2,3); dcm(3,1)-dcm(1,3)];
    case 3
        q([1 2 4]) = 0.25/q(3)*[dcm(3,1)+dcm(1,3); dcm(3,2)+dcm(2,3); dcm(1,2)-dcm(2,1)];
    case 4
        q([1 2 3]) = 0.25/q(4)*[dcm(2,3)-dcm(3,2); dcm(3,1)-dcm(1,3); dcm(1,2)-dcm(2,1)];
end

E=[q(4);q(1);q(2);q(3)];


end

