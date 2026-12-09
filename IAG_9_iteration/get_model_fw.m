function [model_beta,mu,d,cpCost] = get_model_fw(data_Bob,data_Y,Num_landmark,Num_antenas,Num_trData,iter_num)
[data_Bob,mu,d] = normalize_2014(data_Bob);

data_Y = center_2014(data_Y);         % Centralize


num_cp = 0;            
Num_iter = iter_num;             
model_beta_limit = 10;       
model_beta = zeros(Num_landmark*Num_antenas,1); 

for i = 1:Num_iter
    
    grad_Bob = zeros(Num_landmark*Num_antenas,1);
    for j = 1:Num_trData
        grad_Bob = grad_Bob + ...
             data_Bob(j,:)' * (exp(data_Bob(j,:) * model_beta) / ...
            (log(exp(1)) * (1 + exp(data_Bob(j,:) * model_beta))) - ...
            data_Y(j));
        
        num_cp = num_cp + (3 * Num_landmark * Num_antenas + 4);
    end
    
    num_cp = num_cp + (Num_trData - 1) * Num_landmark * Num_antenas;
    
    [maxGrad_Bob,IndexGrad_Bob] = max(abs(grad_Bob));
     
     num_cp = num_cp + Num_landmark * Num_antenas - 1;
     
    %% update beta
    e_k = zeros(Num_landmark*Num_antenas,1);
    e_k(IndexGrad_Bob) = 1;
    s_k = sign(-grad_Bob(IndexGrad_Bob))*model_beta_limit*e_k;

    num_cp = num_cp + Num_landmark * Num_antenas + 3;
    
    gamma = 2/(i+2);

    num_cp = num_cp + 2;
    
    model_beta = (1-gamma)*model_beta+gamma*s_k;
  
    num_cp = num_cp + (3 * Num_landmark * Num_antenas + 1);
    
  
    num_cp = num_cp + 1;
end
model_beta;
mu;
d;
cpCost = num_cp;
