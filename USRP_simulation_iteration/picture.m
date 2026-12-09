clear all;
clc;

%% 误码率
load landmark_false_dfw_0626_5_2_12_1
load landmark_false_iag_0626_5_2_12_1
load landmark_false_fw_0626_5_2_12_1
load landmark_miss_dfw_0626_5_2_12_1
load landmark_miss_iag_0626_5_2_12_1
load landmark_miss_fw_0626_5_2_12_1

num_iter = (1:20)';
figure
plot(num_iter,data_record_error_false_dfw,'r-d','LineWidth',1);hold on
plot(num_iter,data_record_error_miss_dfw,'r->','LineWidth',1);hold on
% plot(num_iter,data_record_error_false_iag,'b-<','LineWidth',1);hold on
% plot(num_iter,data_record_error_miss_iag,'b-.o','LineWidth',1);hold on
plot(num_iter,data_record_error_false_iag,'b-d','LineWidth',1);hold on
plot(num_iter,data_record_error_miss_iag,'b->','LineWidth',1);hold on
% plot(num_iter,data_record_error_false_iag(1,1:15),'b-<','LineWidth',1);hold on
% plot(num_iter,data_record_error_miss_iag(1,1:15),'b-.o','LineWidth',1);hold on
plot(num_iter,data_record_error_false_fw,'k-.d','LineWidth',1);hold on
plot(num_iter,data_record_error_miss_fw,'k-.>','LineWidth',1);hold on

legend('Pf, DFW, M=5, N=2','Pm, DFW,  M=5, N=2','Pf, IAG,  M=5, N=2','Pm, IAG,  M=5, N=2','Pf, FW,  M=5, N=2','Pm, FW,  M=5, N=2')
xlabel('Number of iteration')
ylabel('Average error rate')

%% 通信量
load landmark_comcost_dfw_0626_5_2_12_1
load landmark_comcost_iag_0626_5_2_12_1
load landmark_comcost_fw_0626_5_2_12_1

figure
plot(num_iter,data_record_comCost_dfw,'r-d','LineWidth',1);hold on
plot(num_iter,data_record_comCost_iag,'b->','LineWidth',1);hold on
plot(num_iter,data_record_comCost_fw,'k-d','LineWidth',1);hold on

legend('DFW,  M=5, N=2','IAG,  M=5, N=2','FW,  M=5, N=2')
% ylim([0.4*10^4 2*10^4]);
xlabel('Number of iteration')
ylabel('Communication cost')

%% 计算量
load landmark_cpcost_dfw_0626_5_2_12_1
load landmark_cpcost_iag_0626_5_2_12_1
load landmark_cpcost_fw_0626_5_2_12_1

figure
plot(num_iter,data_record_cpCost_dfw,'r-d','LineWidth',1);hold on
plot(num_iter,data_record_cpCost_iag,'b->','LineWidth',1);hold on
plot(num_iter,data_record_cpCost_fw,'k-d','LineWidth',1);hold on

legend('DFW,  M=5, N=2','IAG,  M=5, N=2','FW,  M=5, N=2')
xlabel('Number of iteration')
ylabel('Computation cost')


