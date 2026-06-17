/* Adapted from pinformatics/VIEW 1_mcareid_nm.sas.
 * Reads a CMS-style hospital provider list, subsets to Texas, and standardizes
 * the hospital name and street address fields (tranwrd / substr / compbl chains).
 * Only the environment is substituted: where the original reads an external CMS
 * CSV file, a small sample of the same column shape is supplied inline with
 * DATALINES, and the data.* library writes target WORK. The name/address
 * standardization logic below is unchanged from the original.
 */

data mcareid0;
	length fname $36 addr $36 city $27;
	informat provider_number best32. ;
	informat hosp_Name $36. ;
	informat Street_Addr $36. ;
	informat City $27. ;
	informat State $2. ;
	informat Zip_Code $10. ;
	format provider_number best12. ;
	format hosp_Name $36. ;
	format Street_Addr $36. ;
	format City $27. ;
	format State $2. ;
	format Zip_Code $10. ;
	infile datalines dsd truncover;
	input provider_number hosp_Name $ Street_Addr $ City $ State $ Zip_Code $;
datalines;
450770,Central Texas Medical Center,1301 Wonder World Dr,San Marcos,TX,78666
452018,Memorial Hermann Hospital,6411 Fannin Street,Houston,TX,77030
450135,University of Texas Medical Branch,301 University Boulevard,Galveston,TX,77555
450358,East Texas Medical Center Tyler,1000 South Beckham Avenue,Tyler,TX,75701
450079,Select Specialty Hospital,3551 Roger Brooke Drive,San Antonio,TX,78234
450289,Houston Methodist Hospital,6565 Fannin Street,Houston,TX,77030
450184,County Regional Rehabilitation Center,4000 North Loop 250 West,Midland,TX,79707
450431,Baylor Medical Center,3500 Gaston Avenue,Dallas,TX,75246
400123,Rhode Island Hospital,593 Eddy Street,Providence,RI,02903
450612,Memorial District Hospital,1100 West Highway 6,Waco,TX,76712
;
run;


proc print data=mcareid0 (obs=10);
run;


 data mcareid0_tx (drop=state);
	set mcareid0 (keep=provider_number hosp_Name Street_addr city Zip_code state);

	where State='TX';
	rename provider_number=mcareid Street_addr=addr hosp_Name=hname Zip_code=zip;

run;

proc print data=mcareid0_tx (obs=10); title " "; run;



data mcareid0_clean(drop=nmcareid);
    set mcareid0_tx(keep=mcareid city addr hname zip rename=( mcareid=nmcareid hname=fname ));

label fname='hosp_Name' addr='Street_Addr' city='City' zip='Zip_Code';
	format _tmpvar $256.;
    format _src _des $256.;
    _src=compbl(fname);
    _des=_src;
    _len=0;
    do _i=1 to length(_src);
    if ('0'<=substr(_src,_i, 1)<='9' or 'A'<=substr(_src,_i, 1)<='Z' or 'a'<=substr(_src,_i, 1)<='z' or
substr(_src,_i, 1)=' ') then do;
    if _len=0 then _des=substr(_src, _i, 1);
    else _des=substr(_des, 1, _len)||substr(_src, _i, 1);
    _len=_len+1;
    end;
    end;
    _tmpvar=left(_des);
    drop _src _des _len _i;
   ;
    name=lowcase(_tmpvar);
    drop _tmpvar;
   ;
    name=tranwrd(name, " inc", " ");
    name=tranwrd(name, " llp", " ");
    name=tranwrd(name, " llc", " ");
    name=tranwrd(name, " at ", " ");
    name=tranwrd(name, " of ", " ");
    name=tranwrd(name, "the ", " ");
    * &outvar=tranwrd(&outvar, "memorial", " ");
    * &outvar=tranwrd(&outvar, "regional", "");
    name=tranwrd(name, "district","");
    name=tranwrd(name, "hospital", "");
    name=tranwrd(name, "hosp", "");
    name=tranwrd(name, "ctr", "center");
    name=tranwrd(name, "cntr", "center");
    name=tranwrd(name, "medical", "med");
    name=tranwrd(name, "tx", "texas");
    name=tranwrd(name, "branch", "br");
    name=tranwrd(name, "county", "co");
    name=tranwrd(name, "rehabilitation", "rehab");
    name=compbl(name);
    name=tranwrd(name, "university texas", "ut");
    name=tranwrd(name, "east texas med center","etmc");
    name=tranwrd(name, "select specialty","ssh");
    * PAPER: must come after ETMC;
    name=tranwrd(name, "med", "");
    name=tranwrd(name, "center", "");
    * &outvar=tranwrd(&outvar, "texas", "");
    name=compbl(name);
    if length(name)<5 then name=lowcase(fname);
   ;
    if nmcareid=450770 then name='centraltexas';
    ******** make all vars char & standardize vars;
	length zip $10;
	format zip $5.;
	c_zip=compress(zip);
	zip=substr(c_zip, 1, 5);
    if ~(0<zip<=99999) then zip='';
   ;
    format _tmpvar $256.;
    format _src _des $256.;
    _src=compbl(addr);
    _des=_src;
    _len=0;
    do _i=1 to length(_src);
	    if ('0'<=substr(_src,_i, 1)<='9' or 'A'<=substr(_src,_i, 1)<='Z' or 'a'<=substr(_src,_i, 1)<='z' or substr(_src,_i, 1)=' ') then do;
	    if _len=0 then _des=substr(_src, _i, 1);
	    else _des=substr(_des, 1, _len)||substr(_src, _i, 1);
	    _len=_len+1;
	    end;
    end;
    _tmpvar=left(_des);
    drop _src _des _len _i;
   ;
    addr=lowcase(_tmpvar);
    ***** ADD common words here. short words use spaces;
    addr=tranwrd(addr, "lane", "ln");
    addr=tranwrd(addr, "circle", "cir");
    addr=tranwrd(addr, "avenue", "ave");
    addr=tranwrd(addr, "drive", "dr");
    addr=tranwrd(addr, "north", "n");
    addr=tranwrd(addr, "south", "s");
    addr=tranwrd(addr, "west", "w");
    addr=tranwrd(addr, "east", "e");
    addr=tranwrd(addr,"boulevard", "blvd");
    addr=tranwrd(addr,"boulvard", "blvd");
    addr=tranwrd(addr,"road","rd");
    addr=tranwrd(addr,"street","st");
    addr=tranwrd(addr,"avenue","ave");
    addr=tranwrd(addr,"loop","lp");
    addr=tranwrd(addr, "highway", "hwy");
    addr=tranwrd(addr, "freeway", "fwy");
    addr=tranwrd(addr, "parkway", "pkwy");
    addr=tranwrd(addr,"3rd","third");
    addr=tranwrd(addr,"2nd","second");
    addr=tranwrd(addr, "ctr", "center");
    addr=tranwrd(addr, "cntr", "center");
    drop _tmpvar;
   ;
    format mcareid $6.;
    mcareid=compress(nmcareid);
    ******** set as appropriate or keep for mult rows;
    _droprow=.; *assigns default value of '.' to _droprow, will be changed in later files to '1' if duplicate row;


run;

proc print data=mcareid0_clean (obs=10); title " "; run;
