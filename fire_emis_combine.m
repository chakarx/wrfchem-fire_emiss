% combine wrffirechemi_d0X_YYYY-MM-DD_HH:MM:SS files to wrffirechemi_d0X 
% CAUTION: Basic global/var attributes are from the first file!
%          Make sure that file of each hour exist!

close all
clear all
clc

s_year  = 2016;
s_month = 10;
s_day   = 02;
e_year  = 2016;
e_month = 10;
e_day   = 03;
domains = 2; 
rawpath = '/home/peixun/USERS/zhangs/fire_emiss/src/'; 


start_date = [s_year,s_month,s_day,0,0,0];
end_date   = [e_year,e_month,e_day,0,0,0];
run_day = datenum(end_date) - datenum(start_date) + 1;
% Although the model ends at 00:00 of end_date, fire_emis of FINN would
% still generate files for the rest 23 hours of end_date
run_frame = run_day * 24;
for idomain = 1 : domains
    out_fn = ['./wrffirechemi_d0',int2str(idomain)];

    if exist(out_fn)
       delete(out_fn)
    end

    out_buffer = [];
    for ihour = 1 : run_frame
        timetmp = datevec(datenum(start_date)+(ihour-1)/24);
        timestr = datestr(timetmp,'yyyy-mm-dd_HH:MM:SS');
        fn = [rawpath,'wrffirechemi_d0',int2str(idomain),'_',timestr];
        if (ihour==1)
            sample_f = ncinfo(fn);
            sample_format = sample_f.Format;
            disp(['Creating output: ',out_fn]);
            for ispc = 1 : length(sample_f.Variables)
                spc_name = sample_f.Variables(ispc).Name;
                spc_dim = sample_f.Variables(ispc).Dimensions;
                spc_size = sample_f.Variables(ispc).Size;
                spc_datatype = sample_f.Variables(ispc).Datatype;
                spc_attr = sample_f.Variables(ispc).Attributes;
                spc_chunksize = sample_f.Variables(ispc).ChunkSize;
                spc_fillvalue = sample_f.Variables(ispc).FillValue;
                spc_deflatelevel = sample_f.Variables(ispc).DeflateLevel;
                spc_shuffle = sample_f.Variables(ispc).Shuffle;
                spc_dim2 = cell(1,2*length(spc_dim));
                for idim = 1 : length(spc_dim)
                    spc_dim2{1,2*idim-1} = spc_dim(idim).Name;
                    if (strcmp(spc_dim(idim).Name,'Time'))
                        %spc_dim2{1,2*idim} = run_frame;
			spc_dim2{1,2*idim} = Inf;
                    else
                        spc_dim2{1,2*idim} = spc_dim(idim).Length;
                    end
                end
                disp(['  ==> creating buffer var of ',spc_name]);
                clear buffer_tmp buffer_size
                buffer_size = spc_size;
                time_var_idx = ceil(find(strcmp(spc_dim2,'Time'))/2);
                sample_f.Variables(ispc).time_var_idx = time_var_idx;
                buffer_size(time_var_idx) = run_frame;
                out_buffer.(spc_name) = zeros(buffer_size);
                disp(['  ==> creating ',spc_name]);
                nccreate(out_fn,spc_name,'Dimensions',spc_dim2,...
                    'Datatype',spc_datatype,'Format',sample_format,...
                    'FillValue',spc_fillvalue,'ChunkSize',spc_chunksize,...
                    'DeflateLevel',spc_deflatelevel,'Shuffle',spc_shuffle);
                if (~isempty(spc_attr))
                    disp(['  ==> writing attributes']);
                    for iattr = 1 : length(spc_attr)
                        ncwriteatt(out_fn,spc_name,spc_attr(iattr).Name,spc_attr(iattr).Value);
                    end
                end
                % read value from each file
                readtmp = ncread(fn,spc_name);
                switch length(spc_size)
                    case 2
                        out_buffer.(spc_name)(:,ihour) = readtmp;
                    case 3
                        out_buffer.(spc_name)(:,:,ihour) = readtmp;
                    case 4
                        out_buffer.(spc_name)(:,:,:,ihour) = readtmp;
                end
            end
                disp(['  ==> writing global attributes']);
            for iattr = 1 : length(sample_f.Attributes)
                attr_name = sample_f.Attributes(iattr).Name;
                clear attr_value
                if strcmp(attr_name,'JULYR')
                    attr_value = timetmp(1);
                elseif strcmp(attr_name,'JULDAY')
                    attr_value = juliandate(timetmp) - juliandate([timetmp(1),1,1,0,0,0]) + 1;
                else
                    attr_value = sample_f.Attributes(iattr).Value;
                end
                ncwriteatt(out_fn,'/',attr_name,attr_value);
            end
        elseif (ihour==run_frame)
            for ispc = 1 : length(sample_f.Variables)
                spc_name = sample_f.Variables(ispc).Name;
                spc_size = sample_f.Variables(ispc).Size;
                readtmp = ncread(fn,spc_name);
                switch length(spc_size)
                    case 2
                        out_buffer.(spc_name)(:,ihour) = readtmp;
                    case 3
                        out_buffer.(spc_name)(:,:,ihour) = readtmp;
                    case 4
                        out_buffer.(spc_name)(:,:,:,ihour) = readtmp;
                end
                disp(['  ==> writing value of ',spc_name]);
                clear writetmp
                writetmp = out_buffer.(spc_name);
                if strcmp(spc_name,'Times')
                    ncwrite(out_fn,spc_name,char(writetmp));
                else
                    ncwrite(out_fn,spc_name,writetmp);
                end
            end
        else
            for ispc = 1 : length(sample_f.Variables)
                spc_name = sample_f.Variables(ispc).Name;
                spc_size = sample_f.Variables(ispc).Size;
                readtmp = ncread(fn,spc_name);
                switch length(spc_size)
                    case 2
                        out_buffer.(spc_name)(:,ihour) = readtmp;
                    case 3
                        out_buffer.(spc_name)(:,:,ihour) = readtmp;
                    case 4
                        out_buffer.(spc_name)(:,:,:,ihour) = readtmp;
                 end
                end
            end
        disp(['Digesting file: ',fn]);
    end
end

