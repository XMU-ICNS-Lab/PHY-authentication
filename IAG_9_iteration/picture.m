clear all;
clc;

%% pf
load landmark_false_dfw_1207_6_6_1
load landmark_false_iag_1207_6_6_1
load landmark_false_fw_1207_6_6_1

num_iter = (1:30)';
figure
plot(num_iter,data_record_error_false_dfw,'r-d','LineWidth',1);hold on
plot(num_iter,data_record_error_false_iag,'b-<','LineWidth',1);hold on
plot(num_iter,data_record_error_false_fw,'k-d','LineWidth',1);hold on

load landmark_false_dfw_1219_6_2_2
load landmark_false_iag_1219_6_2_2
load landmark_false_fw_1219_6_2_2

plot(num_iter,data_record_error_false_dfw(:,1:30),'r-.d','LineWidth',1);hold on
plot(num_iter,data_record_error_false_iag(:,1:30),'b-.<','LineWidth',1);hold on
plot(num_iter,data_record_error_false_fw(:,1:30),'k-.d','LineWidth',1);hold on

legend('Pf, DFW, M=6, N=6','Pf, IAG, M=6, N=6','Pf, FW, M=6, N=6',...
    'Pf, DFW, M=6, N=2','Pf, IAG, M=6, N=2','Pf, FW, M=6, N=2')
grid on;
xlabel('Number of iteration')
ylabel('False alarm rate')

%% pm
load landmark_miss_dfw_1207_6_6_1
load landmark_miss_iag_1207_6_6_1
load landmark_miss_fw_1207_6_6_1

num_iter = (1:30)';
figure
plot(num_iter,data_record_error_miss_dfw,'r-d','LineWidth',1);hold on
plot(num_iter,data_record_error_miss_iag,'b-<','LineWidth',1);hold on
plot(num_iter,data_record_error_miss_fw,'k-d','LineWidth',1);hold on

load landmark_miss_dfw_1219_6_2_2
load landmark_miss_iag_1219_6_2_2
load landmark_miss_fw_1219_6_2_2

plot(num_iter,data_record_error_miss_dfw(:,1:30),'r-.d','LineWidth',1);hold on
plot(num_iter,data_record_error_miss_iag(:,1:30),'b-.<','LineWidth',1);hold on
plot(num_iter,data_record_error_miss_fw(:,1:30),'k-.d','LineWidth',1);hold on

legend('Pm, DFW, M=6, N=6','Pm, IAG, M=6, N=6','Pm, FW, M=6, N=6',...
    'Pm, DFW, M=6, N=2','Pm, IAG, M=6, N=2','Pm, FW, M=6, N=2')
grid on;
xlabel('Number of iteration')
ylabel('Miss detection rate')

%% 通信量
load landmark_comcost_dfw_1207_6_6_1
load landmark_comcost_iag_1207_6_6_1
load landmark_comcost_fw_1207_6_6_1

num_iter = (1:30)';
figure
plot(num_iter,data_record_comCost_dfw,'r-d','LineWidth',1);hold on
plot(num_iter,data_record_comCost_iag,'b->','LineWidth',1);hold on
plot(num_iter,data_record_comCost_fw,'k-d','LineWidth',1);hold on

load landmark_comcost_dfw_1219_6_2_2
load landmark_comcost_iag_1219_6_2_2
load landmark_comcost_fw_1219_6_2_2

plot(num_iter,data_record_comCost_dfw,'r-.d','LineWidth',1);hold on
plot(num_iter,data_record_comCost_iag,'b-.>','LineWidth',1);hold on
plot(num_iter,data_record_comCost_fw,'k-.d','LineWidth',1);hold on

legend('DFW,  M=6, N=6','IAG,  M=6, N=6','FW,  M=6, N=6',...
    'DFW,  M=6, N=2','IAG,  M=6, N=2','FW,  M=6, N=2')
grid on;
ylim([0.4*10^4 2*10^4]);
xlabel('Number of iteration')
ylabel('Communication cost')

%% 计算量
load landmark_cpcost_dfw_1207_6_6_1
load landmark_cpcost_iag_1207_6_6_1
load landmark_cpcost_fw_1207_6_6_1

num_iter = (1:30)';
figure
plot(num_iter,data_record_cpCost_dfw,'r-d','LineWidth',1);hold on
plot(num_iter,data_record_cpCost_iag,'b->','LineWidth',1);hold on
plot(num_iter,data_record_cpCost_fw,'k-d','LineWidth',1);hold on

load landmark_cpcost_dfw_1219_6_2_2
load landmark_cpcost_iag_1219_6_2_2
load landmark_cpcost_fw_1219_6_2_2

plot(num_iter,data_record_cpCost_dfw,'r-.d','LineWidth',1);hold on
plot(num_iter,data_record_cpCost_iag,'b-.>','LineWidth',1);hold on
plot(num_iter,data_record_cpCost_fw,'k-.d','LineWidth',1);hold on

legend('DFW,  M=6, N=6','IAG,  M=6, N=6','FW,  M=6, N=6',...
    'DFW,  M=6, N=2','IAG,  M=6, N=2','FW,  M=6, N=2')
grid on;
xlabel('Number of iteration')
ylabel('Computation cost')


