clc
clear
close all
tic
%% parameter
np=80; %number of particle in each generation
maxit=100; %number of iteration
c1=1;
c2=2; %accelration coeffition
c3=2;
data=load('data.mat');
n=data.n; %number of jobs
m=data.m; %number of machine
%% initial population 
randsol.position=[];
randsol.velocity=[];
randsol.value=[];
pop=repmat(randsol,np,1);
for i=1:np
    x=zeros(m+1,n);
    x(1,:)=randperm(n);
    for j=2:m+1
    x(j,:)=randi([1,3],1,n);
    end
    pop(i).position=x; %position    
    lv(i)=randi(n); %lench of each particle velocity
    v=zeros(lv(i),2);
    for k=1:lv(i)
    v(k,:)=randi(n,1,2); 
    end
    pop(i).velocity=v; %velocity
    [y1,y2]=fitness(pop(i).position,data);
    pop(i).value=[y1,y2]; %value  
end
%% pareto fronte to find Gbest
z.position=zeros(m+1,n);
z.value=zeros(1,2);
p=repmat(z,np,1);
for i=1:np
    p(i).position=pop(i).position;
    p(i).value=pop(i).value;
end
for i=1:np
    pv(i)=[p(i).value(1)];
end
[vo vi]=sort(pv);
p=p(vi);
a=1;
pp(a)=p(1); %pareto
for s=2:length(p)
	if p(s).value(2)>=pp(a).value(2)       
    else
	a=a+1;
    %pp(a)=p(s);
	pp(a,:)=p(s,:);      
	end
end
%u=zeros(length(pp),2);
%for q=1:length(pp)
%	u(q,:)=pp(q).value; 
%end
%filename = 'pareto1.xlsx';
%xlswrite(filename,u);

%pbest
pbest=repmat(z,np,1);
for i=1:np
	pbest(i).position=pop(i).position; %pbest
	pbest(i).value=pop(i).value;
end
    
%gbest
gbest=repmat(z,1,1);
gi=randi(length(pp));
gbest.position=pp(gi).position; %gbest
gbest.value=pp(gi).value;
%% main loop    
for h=1:maxit
    
    vrand.velocity=[];
    vp=repmat(vrand,np,1);
    vg=repmat(vrand,np,1);
    v=repmat(vrand,np,1);
    %update position & velocity
    for i=1:np       
        pbpop(i).position=pop(i).position;
        for l=1:n
            pl=pbest(i).position(1,l);
            if pbpop(i).position(1,l)~=pl
                o=find(pbpop(i).position(1,:)==pl);
                vpb(l,:)=[o,l];
                oo=pbpop(i).position(1,o);
                ll=pbpop(i).position(1,l);
                pbpop(i).position(1,o)=ll;
                pbpop(i).position(1,l)=oo;               
            else
                vpb(l,:)=[0,0];
            end
        end
        bb=1;
        for l=1:n
            if vpb(l,1)~=0 
               vp(i).velocity(bb,:)=vpb(l,:);
               bb=bb+1;  
            end
        end
         
        gbpop(i).position=pop(i).position;
        for l=1:n
            gl=gbest.position(1,l);
            if gbpop(i).position(1,l)~=gl
                u=find(gbpop(i).position(1,:)==gl);
                vgb(l,:)=[u,l];
                uuu=gbpop(i).position(1,u);
                lll=gbpop(i).position(1,l);
                gbpop(i).position(1,u)=lll;
                gbpop(i).position(1,l)=uuu;
            else
                vgb(l,:)=[0,0];
            end
        end
        bbb=1;
        for l=1:n
            if vgb(l,1)~=0 
               vg(i).velocity(bbb,:)=vgb(l,:);
               bbb=bbb+1;  
            end
        end        
        
       sc=c1+c2+c3;
       w1=c1/sc;
       w2=c2/sc;
       w3=c3/sc;
       n1=size(pop(i).velocity,1);
       n2=size(vp(i).velocity,1);
       n3=size(vg(i).velocity,1);
       nn1=round(w1*n1);
       nn2=round(w2*n2);
       nn3=round(w3*n3);
       g1=randperm(n1,nn1);
       g2=randperm(n2,nn2);
       g3=randperm(n3,nn3);
       v(i).velocity=[pop(i).velocity(g1,:);vp(i).velocity(g2,:);vg(i).velocity(g3,:)];
       pop(i).velocity=v(i).velocity;
       
       for e=1:size(pop(i).velocity,1) %position
           op=pop(i).velocity(e,1);
           lp=pop(i).velocity(e,2);
           oop=pop(i).position(:,op);
           llp=pop(i).position(:,lp);
           pop(i).position(:,op)=llp;
           pop(i).position(:,lp)=oop;
       end
       
       [y1,y2]=fitness(pop(i).position,data); %value
       pop(i).value=[y1,y2]; 
                
    end
% pareto fronte
    z.position=zeros(m+1,n);
    z.value=zeros(1,2);
    p=repmat(z,np,1);
    for i=1:np
        p(i).position=pop(i).position;
        p(i).value=pop(i).value;
    end
    for i=1:np
        pv(i)=[p(i).value(1)];
    end
    [vo vi]=sort(pv);
    p=p(vi);
    aa=1;
    ppl=z;
    ppl(aa)=p(1); %pareto
    for f=2:length(p)
    	if p(f).value(2)>=ppl(aa).value(2)       
        else
    	aa=aa+1;
        %ppl(aa)=p(f);      
    	ppl(aa,:)=p(f,:);      
        end
    end

% combine    
    for c=1:length(pp)
        cp(c).position=pp(c).position;
        cp(c).value=pp(c).value;
    end
    zohre(1:length(ppl))=ppl(1:length(ppl));
    zohre(length(ppl)+1:length(ppl)+c)=cp(1:c);
    for d=1:length(zohre)
        ppv(d)=[zohre(d).value(1)];
    end
    [vvo vvi]=sort(ppv);
    zohre=zohre(vvi);
    aaa=1;
    pp=z;
    pp(aaa)=zohre(1); %pareto
    for s=2:length(zohre)
    	if zohre(s).value(2)>=pp(aaa).value(2)       
        else
    	aaa=aaa+1;
    	pp(aaa)=zohre(s);      
        end
    end
    %u=zeros(length(pp),2);
    %for q=1:length(pp)
       %u(q,:)=pp(q).value; 
    %end
    %filename = 'pareto.xlsx';
    %xlswrite(filename,u,h);
    
% update pb & gb
    for i=1:np
        av=sum(pop(i).value)/2;
        avpb=sum(pbest(i).value)/2;
        if av<=avpb
            pbest(i).position=pop(i).position;
            pbest(i).value=pop(i).value;
        end
    end
    
    gi=randi(length(pp));
    gbest.position=pp(gi).position;
    gbest.value=pp(gi).value;
end
u=zeros(length(pp),2);
for q=1:length(pp)
    u(q,:)=pp(q).value; 
end
filename = 'pareto100.xlsx';
xlswrite(filename,u);
disp([ ' Time = '  num2str(toc)])