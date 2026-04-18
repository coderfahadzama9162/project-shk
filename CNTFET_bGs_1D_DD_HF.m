
clc; clear;

addpath(genpath('C:\Users\fahad\OneDrive\Desktop\project-shk\Coos_tool'))
%% Define structure

% set you path to this script
cd 'D:\project_ work'

% info.name       = 'CNTFET_bGs_1D_DD_old_coos_vd0p5';% 'CNTFET_bGs_1D_DD_old_coos_vd0p5_rcnt1p3nm';
info.name       = 'CNTFET_bGs_1D_DD_old_coos_vd1' % for vd=1V

info.transport  = 'dd';

info.ver        = 'coos_v032';
info.type       = '1d';

% set the path to the bin and COOSscripts 
info.COOSscriptDir='C:\\Users\\fahad\\OneDrive\\Desktop\\project-shk\\Coos_tool\\COOS_tool_supp_files\\COOSscripts';
info.COOSbinDir='C:\\Users\\fahad\\OneDrive\\Desktop\\project-shk\\Coos_tool\\COOS_tool_supp_files\\COOScode\\bin';

info.location = 'local';
del_batch(info);

Lgs     = 10e-9;
Lgd     = 10e-9;

% channe length variation

LchVar = 100e-9; % linspace(50,150,5)*1e-9; % m



Vs = 0;
% 
 %VDA =[0.5];   %Vd0.5 V
 %Vg = [0.5 1];

VDA =[1];
Vg = [ 1 2];

for LchIndex = 1:length(LchVar)
    struc           = [];
    struc.device    = 'planar_bg';
    struc.l_ch      = LchVar(LchIndex);
    struc.l_sp      = Lgs;
    struc.l_g       = struc.l_ch - (Lgs+Lgd);
    struc.d_cnt     = 1.3e-9;
    struc.t_ox      = 5e-9;
    struc.l_con     = 10e-9;
    struc.w_cnt     = 200e-9;
   
    struc.h_g       = 15e-9;
    struc.h_con     = 5e-9 + struc.d_cnt;
    struc.l_con_ox  = 10e-9;

    struc.auto_grid = 1;
    struc.n_r       = 8;

    struc.dx_sd     = 2e-9;
    struc.dx_con    = 0.25e-9;
    struc.dx_spmin  = 0.5e-9;
    struc.dx_spmax  = 1e-9;
    struc.dx_g      = 2e-9;

    struc.dy_sd     = 5e-9;% 2e-9;
    struc.dy_cnt    = 0.25e-9;
    struc.dy_toxmin = 0.25e-9;
    struc.dy_toxmax = 0.5e-9;
    struc.dy_g      = 2e-9;

    struc.dz_max    = 10e-9 %2e-9;
    struc.dz_cnt    = 0.25e-9;
    struc.dz_tox    = 5e-9 ;%1e-9;
    struc.dz_con    = 2e-9;%0.5e-9;

    struc.line_model = 'old_coos'; %<--- line charge model
%     struc.line_model = 0; 

 

    % build structure
    inp             = device_struc(struc);

    inp.SEMI.elec           = 1;
    inp.SEMI.hole           = 0;
    inp.CNT.d_cnt           = struc.d_cnt;
    inp.BAND_DEF.type       = 'mintmire';
    inp.BAND_DEF.n_sub      = 1;

    inp.MOB_DEF.type        = 'default';
    inp.MOB_DEF.mu_0        = [3500e-4]; %m^2/Vs
    inp.MOB_DEF.v_sat       = 6.26e5; %m/s
    inp.MOB_DEF.beta        = 0.3625; %-

    inp.CONTACT.mod_name    = 'CONT';

    inp.CONTACT.con_type    = 'schottky';
    inp.CONTACT.sb_type     = 'elec';
    inp.CONTACT.phi_sb      = 0.1;
    inp.CONTACT.schottky_bc = 'landauer';

    inp.DD.n_iter           = 100;
    inp.DD.p_tol            = 1e-4;

    inp.TUNNEL.bbt          = 0;
    
    inp.OUTPUT.cap_lev      = 1;
    inp.OUTPUT.psi_lev      = 0;            % save potential
    inp.OUTPUT.psi_low_xyz  = [0e-9,-5e-9,0];
    inp.OUTPUT.psi_upp_xyz  = [100e-9,5e-9,0];
    
    inp.OUTPUT.spectrum_lev = 1;

    lchString = regexp(sprintf('%1.0f',LchVar(LchIndex)*1e9) ,'\.','split');
    lchFolder = ['Lch_',lchString{1},'nm']; % 
    
    for nd = 1:length(VDA)
        VString = regexp(sprintf('%1.2f',abs(VDA(nd))) ,'\.','split');
 
        % Bias
        inp.BIAS_INFO(1).cont_name = 'S';
        inp.BIAS_INFO(1).bias_fun  = 'TAB';
        inp.BIAS_INFO(1).bias_val  = Vs;
        inp.BIAS_INFO(2).cont_name = 'D';
        inp.BIAS_INFO(2).bias_fun  = 'TAB';
        inp.BIAS_INFO(2).bias_val  = VDA(nd);
        inp.BIAS_INFO(3).cont_name = 'G';
        inp.BIAS_INFO(3).bias_fun  = 'TAB';
        inp.BIAS_INFO(3).bias_val  = Vg;

        inp.OUTPUT.name         = [info.name,'_',lchFolder,'_Vds',VString{1},'p',VString{2},'V'];
        inp.OUTPUT.path         = [info.name,'\\',lchFolder];

        simname = [inp.OUTPUT.name,'.inp'];
        makeinp(inp,[inp.OUTPUT.path, '\', simname]);

        coos_server(info,inp,'SUN',0);
    end
    fclose('all');
end

%% Run Simulation
%%
info.parallelProcess = 2;
coos_server(info,inp,'SUN',1);
fclose('all');


%% Loading data into matlab
% n=1
% s = ['_op',num2str(n)]
% elpaFile_inqu_s = [path,'/',name,'/',name,s,'_',info.transport,'_inqu.elpa'];

%%

  lchString = regexp(sprintf('%1.0f',LchVar(LchIndex)*1e9) ,'\.','split');
  lchFolder = ['Lch_',lchString{1},'nm']; % 
  VString = regexp(sprintf('%1.2f',abs(VDA(1))) ,'\.','split');
path         = [info.name,'\\',lchFolder];
name         = [info.name,'_',lchFolder,'_Vds',VString{1},'p',VString{2},'V'];
 elpaFile_iv = [path,'/',name,'/',name,'_',info.transport,'_iv.elpa'];
 elpaData_iv = read_elpa(elpaFile_iv);


elpaFile_inqu_vg0p5 = [path,'/',name,'/',name,'_op1_',info.transport,'_inqu.elpa'];
disp(elpaFile_inqu_vg0p5)
elpaData_inqu_vg0p5= read_elpa(elpaFile_inqu_vg0p5 );

elpaFile_inqu_vg1 = [path,'\',name,'\',name,'_op2_',info.transport,'_inqu.elpa'];
%elpaFile_inqu_vg1 = [path,'\',name,'_op2_',info.transport,'_inqu.elpa'];
elpaData_inqu_vg1= read_elpa(elpaFile_inqu_vg1 );




%%
% for vd=1V
path         = [info.name,'\',lchFolder];
name         = [info.name,'_',lchFolder,'_Vds',VString{1},'p',VString{2},'V'];
elpaFile_inqu_vg1_vd1 = [path,'\',name,'\',name,'_op1_',info.transport,'_inqu.elpa'];
elpaData_inqu_vg1_vd1= read_elpa(elpaFile_inqu_vg1_vd1 );

elpaFile_inqu_vg2_vd1 = [path,'\',name,'\',name,'_op2_',info.transport,'_inqu.elpa'];
elpaData_inqu_vg2_vd1= read_elpa(elpaFile_inqu_vg2_vd1 );

%generate the Pdiss profile Pd(x) vs tube axis
%dlmwrite('Pd_profile_vd2p5_vg1V_b2bt.txt',[elpaData_inqu_vg1.x+10e-9 gradient(elpaData_inqu_vg1.phi_n).*(-elpaData_inqu_vg1.j_x)],'delimiter','\t');
%% Plotting the results
cd 'C:\\Users\\fahad\\OneDrive\\Desktop\\project-shk\\Coos_tool\\manuscript_Therminic_2025\\Power_profile_simul'
f=figure
% % plot(elpaData_inqu_vg0p25.x.*1e9,gradient(elpaData_inqu_vg0p25.phi_n).*(-elpaData_inqu_vg0p25.j_x).*1e6)
% hold on
plot(elpaData_inqu_vg0p5.x(1:1:end).*1e9,gradient(elpaData_inqu_vg0p5.phi_n(1:1:end)).*(-elpaData_inqu_vg0p5.j_x(1:1:end)).*1e6)
set(gca,'ylim',[0 0.2],'xlim',[-0.1 100.2]);
hold on
plot(elpaData_inqu_vg1.x(1:1:end).*1e9,gradient(elpaData_inqu_vg1.phi_n(1:1:end)).*(-elpaData_inqu_vg1.j_x(1:1:end)).*1e6)
hold on
plot(elpaData_inqu_vg1_vd1.x(1:1:end-1).*1e9,gradient(elpaData_inqu_vg1_vd1.phi_n(1:1:end-1)).*(-elpaData_inqu_vg1_vd1.j_x(1:1:end-1)).*1e6)
hold on
% plot(elpaData_inqu_vg2_vd1.x.*1e9,gradient(elpaData_inqu_vg2_vd1.phi_n).*(-elpaData_inqu_vg2_vd1.j_x).*1e6)
% hold off
% text(55,0.05,'$V_{DS}=0.5V$','FontSize',20,'Color','k','interpreter','Latex')
xlabel('$z$(nm)','interpreter','Latex')
annotation('ellipse',[0.5, 0.21, 0.03, 0.08])
text(30,0.04,'$V_{DS}=1V$','FontSize',18,'Color','k','interpreter','Latex')
annotation('ellipse',[0.85, 0.17, 0.03, 0.1])
text(60,0.015,'$V_{DS}=0.5V$','FontSize',18,'Color','k','interpreter','Latex')
ylabel('$\Delta P_{ch}$ $(\mu W)$','interpreter','Latex')
legend('$V_{GS}$=0.5V','$V_{GS}$=1V','$V_{GS}$=1V','Location','northeast','interpreter','Latex','NumColumns',1)
hold off
% exportgraphics(f,"Pd_bG_wuc_200_rcnt_1.3nm_vg_vd.pdf","Resolution",500)
exportgraphics(f,"Pd_bG_wuc_200_rcnt_1.3nm_vg_vd.jpg","Resolution",300)

%% Power density over the tube volume W/m3 for comsol
Awcnt_n=(pi*(0.65e-9)^2)-(pi*(0.50e-9)^2)
Awcnt=2*pi*0.65e-9.*0.15e-9
pd1=gradient(elpaData_inqu_vg1_vd1.phi_n).*(-elpaData_inqu_vg1_vd1.j_x); % power unit of pd1 is w
pd2=pd1./(gradient(elpaData_inqu_vg1_vd1.x));%power unit of pd2 is w/m
pd_diss1=pd1./(Awcnt_n.*gradient(elpaData_inqu_vg1_vd1.x)); % w/m3 unction of z
f=figure
plot(elpaData_inqu_vg1_vd1.x+10e-9,pd_diss1)% w/m3 unction of z
% plot(elpaData_inqu_vg0p5.x+10e-9,pd1) % power unit of pd2 is w/m
% exportgraphics(f,"Pdiss_vg1_vd1.pdf","Resolution",500)
% data_test= [elpaData_inqu_vg0p5.x+10e-9 pd_diss1];
% dlmwrite('pch_vg1_vd1_test_100nm.txt',data_test);
%%
intg1=trapz(elpaData_inqu_vg1.x+10e-9,(pd2))
intg2=trapz(elpaData_inqu_vg1.x+10e-9,Awcnt_n.*(pd_diss1))

p = (gradient(elpaData_inqu_vg1.phi_n).*(-elpaData_inqu_vg1.j_x).*1e6);
pavg=sum(p)


% %% Read data for generating modified ELPA file
% %%
% info.name   = 'bGs_1D_DD_lchVar';
% info.transport = 'dd';
% 
% info.name   = 'bGs_1D_DD_lchVar';
% info.transport = 'dd';
% % 
% % VDA = [0.1,0.75,1.5,2];
% % Vgs = linspace(0,2.5,51)';
% % VgsModLen = 51;
% 
% VDA = [12];
% % Vgs = linspace(1,1,1)';
% Vgs = 1';
% VgsModLen = 1;
% 
% % 
% ivStruc=[]; inquStruc = [];
% for LchIndex = 1:length(LchVar)
%     lchString = regexp(sprintf('%1.0f',LchVar(LchIndex)*1e9) ,'\\.','split');
%     lchFolder = ['Lch_',lchString{1},'nm']; % 
% %     
%     for nd = 1:length(VDA)
%         VString = regexp(sprintf('%1.2f',abs(VDA(nd))) ,'\.','split');
%           path         = [info.name,'/',lchFolder];
%         name         = [info.name,'_',lchFolder,'_Vds',VString{1},'p',VString{2},'V'];
%       
% %         
%         elpaFile = [path,'/',name,'/',name,'_',info.transport,'_iv.elpa'];
%         elpaFile = [path,'/',name,'/',name,'_',info.transport,'_iv.elpa'];
%         %elpaData = read_elpa(elpaFile);
%         elpaData = read_elpa(elpaFile);
% %         
%         capElpa = read_elpa([path,'/',name,'/',name,'_capacitance.elpa']);
% %         ivStruc{LchIndex}.cpar = capElpa.C_g_g;
%          ivStruc(LchIndex).cpar = capElpa.C_g_g;
% %         
%         ivStruc{LchIndex}.id(:,nd)      = elpaData.I_d(1:VgsModLen);
%         ivStruc{LchIndex}.gm(:,nd)       = gradient(elpaData.I_d(1:VgsModLen))./gradient(Vgs(1:VgsModLen));
%         ivStruc{LchIndex}.qt(:,nd)       = -1*elpaData.Q_ch(1:VgsModLen);
%         ivStruc{LchIndex}.Cgg(:,nd)       = gradient(ivStruc{LchIndex}.qt(:,nd))./gradient(Vgs(1:VgsModLen));
%         ivStruc{LchIndex}.psi_t(:,nd)    = elpaData.psi_mid(1:VgsModLen);
% %         
%         for ng = 1:length(Vgs(1:VgsModLen))
%         
%             opPoint = find(Vgs == Vgs(ng));
% % 
%             elpaFile = [path,'/',name,'/',name,'_op',num2str(opPoint),'_',info.transport,'_inqu'/'elpa'];
%            % inquData = read_elpa(elpaFile);
%               inquData = read_elpa(elpaFile);
%             inquStruc{LchIndex,nd}.x(:,ng) = inquData.x;
%             inquStruc{LchIndex,nd}.WC(:,ng) = inquData.cb1;
%             inquStruc{LchIndex,nd}.WFn(:,ng) = -1*inquData.phi_n;
%             inquStruc{LchIndex,nd}.Jn_x(:,ng) = inquData.jn_x;
%             inquStruc{LchIndex,nd}.Jn_dd_x(:,ng) = inquData.jn_dd_x;
%             inquStruc{LchIndex,nd}.Jn_tun_x(:,ng) = inquData.jn_tun_x;
%             inquStruc{LchIndex,nd}.psi_semi(:,ng) = inquData.psi_semi;
%             inquStruc{LchIndex,nd}.n(:,ng) = inquData.d_n;
% %             
%             ivStruc{LchIndex}.qt_zt(ng,nd)  = q*inquData.d_n(round(length(inquData.x)/2))*LchVar(LchIndex);
%             ivStruc{LchIndex}.WCt(ng,nd)  = inquData.cb1(round(length(inquData.x)/2));
%             ivStruc{LchIndex}.WFnt(ng,nd) = -1*inquData.phi_n(round(length(inquData.x)/2));
% %             
%             ivStruc{LchIndex}.x_ch = inquData.x;
%       end
%         ivStruc{LchIndex}.Cgg_zt(:,nd)       = gradient(ivStruc{LchIndex}.qt_zt(:,nd))./gradient(Vgs(1:VgsModLen));
%     end
% end
% % % 
% % %% save modified Elpa
% % %%
% % % save IV elpa
% % elpaFolder   = 'bGs_1D_DD_elpa';
% % date = datetime('today','Format','yyyy-MM-dd');
% % for LchIndex = 1:length(LchVar)
% %     for nd = 1:length(VDA)
% %         A = [];
% %         ElpaName         = ['ST_bGs1D_idvg_vd',num2str(VDA(nd)),'_lch',num2str(LchVar(LchIndex)*1e9),'_elec'];  % for 2 subbands case - '' & use this file name - ST_bGs1D_cqvg_Vdp1_lsp10.elpa % from prof. check email
% %         ElpaHeader = ['buried gate; tube on high-k gate oxide oxide (HfO2) and covered by low-k oxide (SiO2); lch=',num2str(LchVar(LchIndex)*1e9),'nm; lg=',num2str((LchVar(LchIndex) - (20e-9))*1e9),'nm; lsp=10nm; coos_v031g;  line charge model="old_coos"; Vd=',num2str(num2str(VDA(nd))),'V; zt=',num2str(LchVar(LchIndex)*0.5e9),'nm'];
% %         rowLength = length(ivStruc{LchIndex}.id(:,nd));
% %         n = 1;
% %         A(:,n) = Vgs(1:rowLength); n=n+1;
% %         A(:,n) = VDA(nd)*ones(rowLength,1); n=n+1;
% % %         A(:,n) = Vs*ones(VgsModLen,1); n=n+1;
% %         A(:,n) = ivStruc{LchIndex}.id(:,nd); n=n+1;
% %         A(:,n) = ivStruc{LchIndex}.gm(:,nd); n=n+1;
% %         A(:,n) = ivStruc{LchIndex}.qt(:,nd); n=n+1;
% %         A(:,n) = ivStruc{LchIndex}.psi_t(:,nd); n=n+1;
% %         A(:,n) = ivStruc{LchIndex}.qt_zt(:,nd); n=n+1;
% %         A(:,n) = ivStruc{LchIndex}.WCt(:,nd); n=n+1;
% %         A(:,n) = ivStruc{LchIndex}.WFnt(:,nd); n=n+1;
% %         A(:,n) = ivStruc{LchIndex}.Cgg(:,nd); n=n+1;
% %         A(:,n) = ivStruc{LchIndex}.Cgg_zt(:,nd); n=n+1;
% %         
% %         saveELPA([elpaFolder,'\',char(date),'\','iv\',ElpaName,'.elpa'],A,{'vg','vd','id','gm','qt','psi_t','qt_zt','WCt','WFnt','Cgg','Cgg_zt'},ElpaHeader);
% %         saveELPA([elpaFolder,'\iv\',ElpaName,'.elpa'],A,{'vg','vd','id','gm','qt','psi_t','qt_zt','WCt','WFnt','Cgg','Cgg_zt'},ElpaHeader); 
% %     end
% % end
% % % 
% % %% save modified inqu file
% % for LchIndex = 1:length(LchVar)
% %     for nd = 1:length(VDA)
% %         for ng = 1:length(Vgs)
% %             A = [];
% %             
% %             ElpaName   = ['bGs1D_Vg',num2str(Vgs(ng)),'_Vd',num2str(VDA(nd)),'_lgs',num2str(LchVar(LchIndex)*1e9),'_inqu'];  % for 2 subbands case - '' use this file name - ST_bGs1D_cqvg_Vdp1_lsp10.elpa % from prof. check email
% %             ElpaHeader = ['buried gate; tube on high-k gate oxide oxide (HfO2) and covered by low-k oxide (SiO2); lgs=',num2str(LchVar(LchIndex)*1e9),'nm; lg=',num2str((struc.l_ch - (LchVar(LchIndex)+10e-9))*1e9),'nm; lgd=10nm; coos_v031g;  line charge model="old_coos"; Vg=',num2str(Vgs(ng)),'V; Vd=',num2str(num2str(VDA(nd))),'V;'];
% %             
% %             n = 1;
% %             A(:,n) = inquStruc{LchIndex,nd}.x(:,ng); n=n+1;
% %             A(:,n) = inquStruc{LchIndex,nd}.WC(:,ng); n=n+1;
% %             A(:,n) = inquStruc{LchIndex,nd}.WFn(:,ng); n=n+1;
% %             A(:,n) = inquStruc{LchIndex,nd}.Jn_x(:,ng); n=n+1;
% %             A(:,n) = inquStruc{LchIndex,nd}.Jn_dd_x(:,ng); n=n+1;
% %             A(:,n) = inquStruc{LchIndex,nd}.Jn_tun_x(:,ng); n=n+1;
% %             A(:,n) = inquStruc{LchIndex,nd}.n(:,ng); n=n+1;
% %             A(:,n) = inquStruc{LchIndex,nd}.psi_semi(:,ng); n=n+1;
% % 
% %             saveELPA([elpaFolder,'\',char(date),'\','inqu\',ElpaName,'.elpa'],A,{'x','WC','WFn','Jn_x','n','psi_semi'},ElpaHeader); %
% %             saveELPA([elpaFolder,'\','inqu\',ElpaName,'.elpa'],A,{'x','WC','WFn','Jn_x','n','psi_semi'},ElpaHeader); %
% %         end
% %     end
% % end
% % % 
% % % %% Plot -> Total tube charge per channel length (broken lines) and tube charge density (Solid lines)
% % % %%
% % f_log = 0; % flag for semilog plot
% % LchIndex    = 1;
% % Lgs         = 10e-9;
% % Lgd         = 10e-9;
% % l_ch        = 100e-9;
% % LchVar      = [1]*Lgs;
% % % VDA_plot    = [0.1,0.75,2];
% % VDA_plot    = [1];
% % hFig = cfigure(70); hPlot = [];
% % for i = 1:length(VDA_plot)
% %     nd = find(VDA == VDA_plot(i));
% %     if f_log==1
% %         hPlot(i) = semilogy(Vgs,ivStruc{LchIndex}.qt(:,nd)*1e18/(l_ch*1e6),[char(hGraph.specLine(i+1)),'b'],'LineWidth',2); hold on;
% %     else
% %         hPlot(i) = plot(Vgs,ivStruc{LchIndex}.qt(:,nd)*1e18/(l_ch*1e6),[char(hGraph.specLine(i+1)),'b'],'LineWidth',2); hold on;
% %     end
% %     plot(Vgs,ivStruc{LchIndex}.qt_zt(:,nd)*1e18/(l_ch*1e6),'-k'); hold on;
% % end
% % hleg = legend(hPlot,num2str(VDA_plot'),'Location','NorthWest'); title(hleg,'$V_{\rm{D''S''}}$(V)','interpreter','latex');
% % % for Qt at Zt
% % preProcess(hFig,'$V_{\rm{G''S''}}$ (V)','$Q''_{\rm{tn}},\,Q_{\rm{tn}}/l_{\rm{ch}}\,(\rm{aC/\mu m})$');
% % if f_log==1
% %     axis([0 1 5e-5 1e2]); yticks([1e-4 1e-2 1e-0 1e2]); xticks([0 0.25 0.5 0.75 1]);
% %     hleg.Location = 'Southeast';
% % else
% %     xlim([min(Vgs) max(Vgs)]);
% % end
% % %% save figure
% % if f_log==1
% %     FigureExporter(70,'pdf','Qtzt_Qt_log_Vg_bGs_CNTFET',300,0)
% % else
% %     FigureExporter(70,'pdf','Qtzt_Qt_Vg_bGs_CNTFET',300,0)
% % end
% % 
% % % %% Plot -> Conduction band edge and electron Fermi level
% % % %%
% % LchIndex    = 1;
% % % VDA_plot    = [0.1,0.75,2];
% %  VDA_plot    = [1];
% % % VGS_plot    = 0.25;
% %  VGS_plot    = 1;
% % 
% % hFig = cfigure(72); hPlot = [];
% % for i = 1:length(VDA_plot)
% %     nd = find(VDA == VDA_plot(i));
% %     ng = find(Vgs == VGS_plot);
% %     
% %     hPlot(1) = plot(inquStruc{LchIndex,nd}.x(:,ng)*1e9,inquStruc{LchIndex,nd}.WC(:,ng),'-k','LineWidth',2); hold on;
% %     hPlot(2) = plot(inquStruc{LchIndex,nd}.x(:,ng)*1e9,inquStruc{LchIndex,nd}.WFn(:,ng),'--k','LineWidth',2); hold on;
% % end
% % hleg = legend(hPlot,{'$W_{C}$','$W_{Fn}$'},'Location','SouthWest','interpreter','Latex');
% % xticks([0 20 40 60 80 100]);
% % ylim([-0.4 0.2]); yticks([-0.4 -0.3 -0.2 -0.1 0 0.1 0.2]);
% % % ylim([-1 0.2]); %yticks([-0.4 -0.3 -0.2 -0.1 0 0.1 0.2]);
% % preProcess(hFig,'$z$ (nm)','$W$ (eV)');
% % %% save figure
% % FigureExporter(72,'png','WC-WFn-x_Vgp25-Vd-var_tG-1D_phib-0p1',300,0)
% % % FigureExporter(72,'png','WC-WFn-x_Vg1-Vd-var_tG-1D_phib-0p1',300,0)
% % 
% % %% PLot WC(zt) and Wfn(zt) vs V_G'S' (at each V_D'S')
% % %%
% % info.name   = 'bGs_1D_DD_lchVar';
% % info.transport = 'dd';
% % % 
% % % LchVar = [10]*1e-9;
% %  LchVar = [100]*1e-9;
% % % VD_Plot = [0.1,0.75,1.5,2];
% % % Vgs = linspace(0,2.5,51)';
% % 
% %  VD_Plot = [1];
% % Vgs = linspace(1,1,1)';
% % 
% % hFig = cfigure(19);
% % clear plotList;
% % WCt=[];  Wfnt=[];
% % for LchIndex = 1:length(LchVar)
% %     lchString = regexp(sprintf('%1.0f',LchVar(LchIndex)*1e9) ,'\.','split');
% %     lchFolder = ['Lch_',lchString{1},'nm'];
% % %     
% %     for nd = 1:length(VD_Plot)
% %         VString = regexp(sprintf('%1.2f',abs(VD_Plot(nd))) ,'\.','split');
% %         VdsString = ['_Vds',VString{1},'p',VString{2},'V'];
% %         name         = [info.name,'_',lchFolder,VdsString];
% %         path         = [info.name,'/',lchFolder];
% %         
% %         for ng = 1:length(Vgs)
% % %         
% %             opPoint = find(Vgs == Vgs(ng));
% %             elpaFile = [path,'/',name,'/',name,'_op',num2str(opPoint),'_',info.transport,'_inqu.elpa'];
% %             inquData = read_elpa(elpaFile);
% % 
% %             WCt(ng)    = inquData.cb1(round(length(inquData.x)/2));
% %             Wfnt(ng) = -1*inquData.phi_n(round(length(inquData.x)/2));
% %         end
% % %         
% %         plotList(1) = plot(Vgs,WCt,'-','Color','k'); hold on; %  hGraph.Colors(nd)
% %         plotList(2) = plot(Vgs,Wfnt,'--','Color','b'); hold on; % hGraph.Colors(nd)
% %         plotList(3) = plot(Vgs,-VD_Plot(nd)*ones(length(Vgs),1),'-.','Color',[0.5 0.5 0.5]); hold on; % hGraph.Colors(nd)
% %     end
% % end
% % hleg = legend(plotList,{'$W_{\rm{Ct}}$','$W_{\rm{Fnt}}$','$W_{\rm{FD}}$'},'Location','best','Interpreter','latex');
% % preProcess(hFig,'$V_{\rm{G''S''}}$ (V)','$W$ (eV)');
% % arrowString = {['$V_{\rm{D''S''}}/\rm{V}=',arr2Str(VD_Plot),'$']};
% % % annotation(hFig,'textarrow',[0.6 0.88],[0.84 0.2],'String',arrowString,'interpreter','latex','Color','r');
% % ylim([-2.1 0.5])
% % 
% % %% Figure export
% % FigureExporter(19,'pdf',['Wct_Wfnt_vs_Vg_bGs1D_',info.transport],300,0);
% % % 
% % % %%
% % % 
% % % 
% % % 
% % % 
% % % 
% % % 
% % % 
% % % 
% % % 
% % % 
% % % 
% % % 
% % % 
% % % 
% % % 
% % % 
% % % 
% % % 
% % 
% % 
% % 
% %  