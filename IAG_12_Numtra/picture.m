clear all;
clc;

%% ÎóÂëÂÊ
load numtraData_false_dfw_0323_5_4_1
load numtraData_false_iag_0323_5_4_1
load numtraData_miss_dfw_0323_5_4_1
load numtraData_miss_iag_0323_5_4_1

%% 0322
% num_trData = [5;10;20;50;100;150];
%% 0323
num_trData = [5;10;20;50;75;100];

figure
plot(num_trData,data_record_error_false_dfw,'r-d','LineWidth',1.3);hold on
plot(num_trData,data_record_error_miss_dfw,'b->','LineWidth',1.3);hold on
plot(num_trData,data_record_error_false_iag,'g-<','LineWidth',1.3);hold on
plot(num_trData,data_record_error_miss_iag,'k-o','LineWidth',1.3);hold on

load numtraData_false_dfw_0323_5_2_1
load numtraData_false_iag_0323_5_2_1
load numtraData_miss_dfw_0323_5_2_1
load numtraData_miss_iag_0323_5_2_1

plot(num_trData,data_record_error_false_dfw,'r-.d','LineWidth',1.3);hold on
plot(num_trData,data_record_error_miss_dfw,'b-.>','LineWidth',1.3);hold on
plot(num_trData,data_record_error_false_iag,'g-.<','LineWidth',1.3);hold on
plot(num_trData,data_record_error_miss_iag,'k-.o','LineWidth',1.3);hold on

load numtraData_false_dfw_0323_3_2_1
load numtraData_false_iag_0323_3_2_1
load numtraData_miss_dfw_0323_3_2_1
load numtraData_miss_iag_0323_3_2_1

plot(num_trData,data_record_error_false_dfw,'r--d','LineWidth',1.3);hold on
plot(num_trData,data_record_error_miss_dfw,'b-->','LineWidth',1.3);hold on
plot(num_trData,data_record_error_false_iag,'g--<','LineWidth',1.3);hold on
plot(num_trData,data_record_error_miss_iag,'k--o','LineWidth',1.3);hold on


% legend('Pf, dFW, M=5, N=4','Pm, dFW, M=5, N=4','Pf, IAG, M=5, N=4','Pm, IAG, M=5, N=4',...
%     'Pf, dFW, M=5, N=2','Pm, dFW, M=5, N=2','Pf, IAG, M=5, N=2','Pm, IAG, M=5, N=2',...
%     'Pf, dFW, M=3, N=2','Pm, dFW, M=3, N=2','Pf, IAG, M=3, N=2','Pm, IAG, M=3, N=2')
legend('Pf, dFW, 5*4','Pm, dFW, 5*4','Pf, IAG, 5*4','Pm, IAG, 5*4',...
    'Pf, dFW, 5*2','Pm, dFW, 5*2','Pf, IAG, 5*2','Pm, IAG, 5*2',...
    'Pf, dFW, 3*2','Pm, dFW, 3*2','Pf, IAG, 3*2','Pm, IAG, 3*2')
xlabel('Number of training data')
ylabel('Average error rate')
grid on;

%% ¼ÆËãÁ¿
% load numtraData_cpcost_fw_1202_6_6_1
% load numtraData_cpcost_iag_1202_6_6_1
% load numtraData_cpcost_dfw_1202_6_6_1
% 
% figure
% plot(num_landmark,data_record_cpCost_fw,'r-d','LineWidth',1);hold on
% plot(num_landmark,data_record_cpCost_iag,'b->','LineWidth',1);hold on
% plot(num_landmark,data_record_cpCost_dfw,'k-o','LineWidth',1);hold on
% 
% load landmark_cpcost_fw_1202_6_3_1
% load landmark_cpcost_iag_1202_6_3_1
% load landmark_cpcost_dfw_1202_6_3_1
%  
% plot(num_landmark,data_record_cpCost_fw,'r-.d','LineWidth',1);hold on
% plot(num_landmark,data_record_cpCost_iag,'b-.>','LineWidth',1);hold on
% plot(num_landmark,data_record_cpCost_dfw,'k-.o','LineWidth',1);hold on
% 
% legend('FW, N=6','IAG, N=6','DFW, N=6','FW, N=3','IAG, N=3','DFW, N=3')
% xlabel('Number of landmark')
% ylabel('Computation cost')


