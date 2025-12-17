% --------------------------------------------------------------------
% animation
% --------------------------------------------------------------------
figure(100);
clear LDtop
clear LDbottom
% view(30,30);%az,al
% view(90,0);
% --------------------------------------------------------------------
axis equal;
axis manual;
fs = 12;
pps = [20 20];
% fname = 'Segoe UI Light';
fname = 'Times New Roman';


set(gcf, 'PaperUnits','Centimeters');
    set(gcf, 'PaperSize',pps);
    papersize=get(gcf,'PaperSize');
    set(gcf, 'PaperPosition',[0,0,papersize(1), papersize(2)]); 
    set(gca,'FontSize',fs,'FontName',fname );
    
grid on;
area_x = [DEM_X(1,1), DEM_X(end,end)];
area_y = [DEM_Y(1,1), DEM_Y(end,end)];
area_z = [-1.5, 4.5];

xlabel('x [m]');
ylabel('y [m]');
zlabel('z [m]');
colormap hot
surf(DEM_X,DEM_Y,DEM_Z, 'EdgeColor','none');
axis equal;

view(-20,10);
 
 
set(gcf, 'Position',[50 20 50+800 20+600]);
% set(gcf, 'Renderer', 'OpenGL');
ttt=linspace(0,pi/2,10);
ttt2=linspace(0,2*pi,40);
rrr=0.1;

XXX=[0;0;0];YYY=XXX;

% ----------------------------------------------
httop    = line(XXX,YYY,'Color','c');
htbottom = line(XXX,YYY,'Color','m');
for iii=1:1:N
    ht(iii) = line(XXX,YYY,'Color','k');
    htnm(iii) = line(XXX,YYY,'Color','k');
    htcolmun(iii) = line(XXX,YYY,'Color','k');
    htleg(iii) = line(XXX,YYY,'Color','k');
end
% ht1=line(X,Y,'Color','k');%%%%%%%%%
% ht2=line(X,Y,'Color','k');%%%%%%%%%
% ht3=line(X,Y,'Color','k');
% ht4=line(X,Y,'Color','k');
% ht5=line(X,Y,'Color','k');
% ht6=line(X,Y,'Color','k');
% ht7=line(X,Y,'Color','k');
% ht8=line(X,Y,'Color','k');
% ht9=line(X,Y,'Color','k');
% ht10=line(X,Y,'Color','k');
ht901=line(XXX,YYY,'Color','b');
ht902=line(XXX,YYY,'Color','g');
ht903=line(XXX,YYY,'Color','r');
%ht501=text(min(area_x)+norm(area_x)/100, min(area_y)+norm(area_y)/100, min(area_z)+norm(area_z)/100,' ', 'HorizontalAlignment','left', 'VerticalAlignment','baseline', 'FontName' , 'Courier');
ht401=title(' ','FontSize',fs*1.5,'FontName',fname);
%
for iii=1:1:N
    htnm(iii)=text(0,0,0,num2str(iii),'HorizontalAlignment','left','VerticalAlignment','top','FontSize',fs-1,'FontName',fname);
end


%%%%色つきはここをON%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% whitebg([1 1 1]);
% realcolorswitch = 0;% 1:ON
% if realcolorswitch ==1
%     whitebg([0 0 0]);
%     set(gcf,'InvertHardcopy','off');
%     set(ht1, 'FaceColor',[220/255 220/255 10/255]*0.5, 'EdgeColor','w');%ボディA
%     set(ht2, 'FaceColor',[220/255 220/255 200/255]*0.5, 'EdgeColor','w');%右パッド
%     set(ht3, 'FaceColor',[200/255 200/255 200/255]*0.5, 'EdgeColor','w');%左パッド
%     set(ht4, 'Color',[200/255 200/255 200/255]*0.5);%右ストラット
%     set(ht5, 'Color',[200/255 200/255 200/255]*0.5);%右ストラット
%     ht10=patch([0 0 0 0], [0 0 0 0],'w');
%     set(ht10, 'FaceColor',[0/255 10/255 160/255]*0.75, 'EdgeColor','w');%パネル
%     set(ht10, 'EraseMode', 'normal');
% end
%%%%%
% set(httop, 'EraseMode', 'normal');
% set(htbottom, 'EraseMode', 'normal');
% for iii=1:1:N
%     set(ht(iii), 'EraseMode', 'normal');% 
%     set(htcolmun(iii), 'EraseMode', 'normal');% 
%     set(htnm(iii), 'EraseMode', 'normal');% 
%     set(htleg(iii), 'EraseMode', 'normal');
% end
% 
% set(ht901, 'EraseMode', 'normal');
% set(ht902, 'EraseMode', 'normal');
% set(ht903, 'EraseMode', 'normal');


xlim(area_x);ylim(area_y);zlim(area_z);

% --------------------------------------------------------------------
figure(100);
idx=1;
[Name,Path]=uiputfile({'*.avi', 'Avi Files(*.avi)'}, 'AVI-file Save As...　不要ならキャンセルでスキップ');
if  isequal(Name,0)||isequal(Path,0)
    idx=0;
else
    idx=1;
    filename1=fullfile(Path,Name);
    writerObj=VideoWriter(filename1);
    open(writerObj);
end


dk =round(1/simParam.dt/100);
tt = out.tout;
YY = squeeze(out.YY.Data)';
% --------------------------------------------------------------------

mp=jet(1001);

kkk=1;
figure(100);
% 状態変数からの取り出し
while kkk<=length(tt)
    Roa =YY(kkk,1:3)';
    Eoa =YY(kkk,4:7)';
    RoiC =YY(kkk,8:(8+3*N)-1)';
    Voa =YY(kkk,(8+3*N):(8+3*N)+2)';
    Omoa=YY(kkk,(8+3*N)+2+1:(8+3*N)+2+2+1)';
    VoiC =YY(kkk,(8+3*N)+2+2+1+1:(8+3*N)+2+2+1+1+(8+3*N)-1-8)';
    %
    for iii=1:1:N
        Roi(:,iii) = RoiC(3*(iii-1)+1:3*(iii-1)+3);
        Voi(:,iii) = VoiC(3*(iii-1)+1:3*(iii-1)+3);
    end
%     Roa =YY(i,1:3)';%                          状態変数からの取り出し
%     Eoa =YY(i,4:7)';
%     Rob =YY(i,8:10)';
%     Roc=YY(i,11:13)';
%     Rod =YY(i,14:16)';
%     Roe =YY(i,17:19)';
%     Voa =YY(i,20:22)';
%     Omoa=YY(i,23:25)';
%     Vob =YY(i,26:28)';
%     Voc =YY(i,29:31)';
%     Vod =YY(i,32:34)';
%     Voe =YY(i,35:37)';
    
    Coa = EtoC(Eoa);
    
    for iii=1:1:N
        ROoi(:,iii) = Roa + Coa*RAai(:,iii);%世界座標へ
        ROoi2(:,iii) = Roa + Coa*RAai2(:,iii);
    end
    %フットパッドへのベクトル（O座標系）
    for iii=1:1:N
        ROoj(:,iii) = Roi(:,iii);%Roa + Coa*RAaj(:,i);%世界座標へ
    end
    %脚取付位置とフットパッドの相対ベクトル（O座標系）
    for iii=1:1:N
        ROij(:,iii) = ROoj(:,iii)-ROoi(:,iii);
    end

    % -------------
    LDtop = [ROoi2, ROoi2(:,1)];
    LDbottom = [ROoi, ROoi(:,1) ];
    
    for iii=1:1:N
        LDcolumn(:,:,iii) = [ROoi2(:,iii) ROoi(:,iii)];
        LDleg(:,:,iii) = [ROoi(:,iii) ROoj(:,iii)];
    end

    
    LD901=[Roa Roa+Coa*dx*0.25];
    LD902=[Roa Roa+Coa*dy*0.25];
    LD903=[Roa Roa+Coa*dz*0.25];

    
    set(httop, 'XData', LDtop(1,:), 'YData', LDtop(2,:), 'ZData', LDtop(3,:));
    set(htbottom, 'XData', LDbottom(1,:), 'YData', LDbottom(2,:), 'ZData', LDbottom(3,:));
    for iii=1:1:N
        set(htcolmun(iii), 'XData', LDcolumn(1,:,iii), 'YData', LDcolumn(2,:,iii), 'ZData', LDcolumn(3,:,iii));
        set(htleg(iii), 'XData', LDleg(1,:,iii), 'YData', LDleg(2,:,iii), 'ZData', LDleg(3,:,iii));
        set(htnm(iii),'Position', 0.5*(ROoj(:,iii)+ROoi(:,iii))+[0;0.1;0]);
    end

    set(ht901, 'XData', LD901(1,:), 'YData', LD901(2,:), 'ZData', LD901(3,:));
    set(ht902, 'XData', LD902(1,:), 'YData', LD902(2,:), 'ZData', LD902(3,:));
    set(ht903, 'XData', LD903(1,:), 'YData', LD903(2,:), 'ZData', LD903(3,:));
    set(ht401, 'String', [ '  t = ', num2str(tt(kkk),'%.3f'), ' [s]']);
 
    zlim(area_z);
    % ------------------------
    if idx==1
        MovFrame=getframe(gcf);
        writeVideo(writerObj,MovFrame);
    end    
    drawnow;
    %k=k+4;%40;%400;
    kkk=kkk+dk;
    %%%%% ↓連番画像生成部 %%%%%%
    %if mod(k,1)==0
%         saveas(figure(100),strcat('.\LDC\PP__', num2str(i),'.png'),'png');
    %end
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%
end
if idx==1
close(writerObj);
end

