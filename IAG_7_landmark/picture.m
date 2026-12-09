clear all;
clc;

%% 误码率
%% pf
load landmark_false_dfw_1207_6_6_1
load landmark_false_iag_1207_6_6_1
load landmark_false_fw_1207_6_6_1

num_landmark = [1;2;3;4;5;6];
figure
plot(num_landmark,data_record_error_false_dfw,'r-d','LineWidth',1);hold on
plot(num_landmark,data_record_error_false_iag,'b-<','LineWidth',1);hold on
plot(num_landmark,data_record_error_false_fw,'k-o','LineWidth',1);hold on

load landmark_false_dfw_1207_6_1_1
load landmark_false_iag_1207_6_1_1
load landmark_false_fw_1207_6_1_1

plot(num_landmark,data_record_error_false_dfw,'r-.d','LineWidth',1);hold on
plot(num_landmark,data_record_error_false_iag,'b-.<','LineWidth',1);hold on
plot(num_landmark,data_record_error_false_fw,'k-.o','LineWidth',1);hold on
legend('Pf, DFW, N=6','Pf, IAG, N=6','Pf, FW, N=6','Pf, DFW, N=1','Pf, IAG, N=1','Pf, FW, N=1')
grid on;
xlabel('Number of landmark')
ylabel('False alarm rate')

%% pm
load landmark_miss_dfw_1207_6_6_1
load landmark_miss_iag_1207_6_6_1
load landmark_miss_fw_1207_6_6_1

num_landmark = [1;2;3;4;5;6];
figure
plot(num_landmark,data_record_error_miss_dfw,'r-d','LineWidth',1);hold on
plot(num_landmark,data_record_error_miss_iag,'b-<','LineWidth',1);hold on
plot(num_landmark,data_record_error_miss_fw,'k-o','LineWidth',1);hold on

load landmark_miss_dfw_1207_6_1_1
load landmark_miss_iag_1207_6_1_1
load landmark_miss_fw_1207_6_1_1
 
plot(num_landmark,data_record_error_miss_dfw,'r-.d','LineWidth',1);hold on
plot(num_landmark,data_record_error_miss_iag,'b-.<','LineWidth',1);hold on
plot(num_landmark,data_record_error_miss_fw,'k-.o','LineWidth',1);hold on

legend('Pm, DFW, N=6','Pm, IAG, N=6','Pm, FW, N=6','Pm, DFW, N=1','Pm, IAG, N=1','Pm, FW, N=1')
grid on;
xlabel('Number of landmark')
ylabel('Miss detection rate')


%% 通信量
load landmark_comcost_dfw_1207_6_6_1
load landmark_comcost_iag_1207_6_6_1
load landmark_comcost_fw_1207_6_6_1

figure
plot(num_landmark,data_record_comCost_dfw,'r-d','LineWidth',1);hold on
plot(num_landmark,data_record_comCost_iag,'b->','LineWidth',1);hold on
plot(num_landmark,data_record_comCost_fw,'k-o','LineWidth',1);hold on

load landmark_comcost_dfw_1207_6_4_1
load landmark_comcost_iag_1207_6_4_1
load landmark_comcost_fw_1207_6_4_1

plot(num_landmark,data_record_comCost_dfw,'r-.d','LineWidth',1);hold on
plot(num_landmark,data_record_comCost_iag,'b-.<','LineWidth',1);hold on
plot(num_landmark,data_record_comCost_fw,'k-.o','LineWidth',1);hold on

load landmark_comcost_dfw_1207_6_2_1
load landmark_comcost_iag_1207_6_2_1
load landmark_comcost_fw_1207_6_2_1

plot(num_landmark,data_record_comCost_dfw,'r--d','LineWidth',1);hold on
plot(num_landmark,data_record_comCost_iag,'b--<','LineWidth',1);hold on
plot(num_landmark,data_record_comCost_fw,'k--o','LineWidth',1);hold on

legend('DFW, N=6','IAG, N=6','FW, N=6','DFW, N=4','IAG, N=4','FW, N=4','DFW, N=1','IAG, N=1','FW, N=1')
grid on;
xlabel('Number of landmark')
ylabel('Communication cost')

%% 计算量
load landmark_cpcost_dfw_1207_6_6_1
load landmark_cpcost_iag_1207_6_6_1
load landmark_cpcost_fw_1207_6_6_1

figure
plot(num_landmark,data_record_cpCost_dfw,'r-d','LineWidth',1);hold on
plot(num_landmark,data_record_cpCost_iag,'b-<','LineWidth',1);hold on
plot(num_landmark,data_record_cpCost_fw,'k-o','LineWidth',1);hold on

load landmark_cpcost_dfw_1207_6_1_1
load landmark_cpcost_iag_1207_6_1_1
load landmark_cpcost_fw_1207_6_1_1

plot(num_landmark,data_record_cpCost_dfw,'r-.d','LineWidth',1);hold on
plot(num_landmark,data_record_cpCost_iag,'b-.<','LineWidth',1);hold on
plot(num_landmark,data_record_cpCost_fw,'k-.o','LineWidth',1);hold on

legend('DFW, N=6','IAG, N=6','FW, N=6','DFW, N=1','IAG, N=1','FW, N=1')
grid on;
xlabel('Number of landmark')
ylabel('Computation cost')


