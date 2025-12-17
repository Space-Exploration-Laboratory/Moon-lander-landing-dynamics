function [ Y ] = signz( X, ZeroZoneWidth )
%signz ゼロゾーン付シグナム関数
%   Xが引数　ZeroZoneWidth ( > 0) が不感帯幅

if X> ZeroZoneWidth*0.5
    Y=1;
elseif X<-ZeroZoneWidth*0.5
    Y=-1;
else
    Y=0;
end


end

