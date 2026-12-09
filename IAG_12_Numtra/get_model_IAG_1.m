
function [beta_IAG,mu,d,cpCost] = get_model_IAG_1(data_Bob,data_Y,Num_landmark,Num_antenas,Num_trData,iter_num)
[data_Bob,mu,d] = normalize_2014(data_Bob); % normalize
data_Y = center_2014(data_Y); % centralize

%% Initialization
num_cp = 0; 
Num_iter = iter_num; 
Num_train = Num_trData; 
model_beta = zeros(Num_landmark * Num_antenas, Num_train); 
beta_IAG = zeros(Num_landmark * Num_antenas,1);

gamma = 1/100000000; 

%% x_1
g_k = zeros(Num_landmark * Num_antenas,1);
for i = 1:Num_train
    g_k = g_k + data_Bob(i,:)' * (-data_Y(i) + ...
        exp(data_Bob(i,:) * model_beta(:,i))/(1+exp(data_Bob(i,:) * model_beta(:,i))));
    
    num_cp = num_cp + (3 * Num_landmark * Num_antenas + 4);
end


num_cp = num_cp + (Num_trData - 1) * Num_landmark * Num_antenas;

model_beta(:,1) = model_beta(:,1) - gamma * g_k;

num_cp = num_cp + 2 * Num_landmark * Num_antenas;
beta_IAG = model_beta(:,1);

%% start
for k = 1:Num_iter
    g_k = zeros(Num_landmark * Num_antenas,1);
    for i = 1:Num_train
        g_k = g_k + data_Bob(i,:)' * (-data_Y(i) + ...
            exp(data_Bob(i,:) * model_beta(:,i))/(1+exp(data_Bob(i,:) * model_beta(:,i))));
    end
    
    num_cp = num_cp + (Num_train -1) * Num_landmark * Num_antenas + (3 * Num_landmark * Num_antenas + 4);
    
    model_beta(:,mod(k,Num_train)+1) = beta_IAG - gamma * g_k;
    
    num_cp = num_cp + 2 * Num_landmark * Num_antenas;
    
    beta_IAG =  model_beta(:,mod(k,Num_train)+1);
    
    num_cp = num_cp + 2;
    
    
    num_cp = num_cp + 1;
    
end
cpCost = num_cp;