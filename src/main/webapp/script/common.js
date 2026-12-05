if(!window.console) console = {log:function(){}};

/**
날짜체크   : valid Date
**/
function validDate(date) {
    if(date.length == 8 ) {
        year  = date.substring(0,4);
        month = date.substring(4,6);
        day   = date.substring(6,8);
    } else if ( date.length == 6) {
        year  = date.substring(0,2);
        month = date.substring(2,4);
        day   = date.substring(4,6);
    } else {
        return false;
    }

    if (year < '1900') return false;
    if (month < '01' || month > '12') return false;
    if (day < '01' || day > '31') return false;
    switch (month) {
        case '02' :  if ((year%4 == 0 && year%100 != 0) || year%400 == 0) {
                     if (day > 29) return false;
                  } else {
                    if (day > 28) return false;
                  }
                  break;
        case '04' :
        case '06' :
        case '09' :
        case '11' : if (day > 30) return false;
    }
    return true;
}

/**
==================================================================================
시간체크
validDate("230001") ==> true,  validDate("230099") ==> false
==================================================================================
*/
function validTime(val) {
	if(val.length == 0) return true;
	if(val.length != 6) return false;
	if(parseInt(val) == "NaN") return false;
	
	var hh = val.substr(0, 2);
	var mi = val.substr(2, 2);
	var ss = val.substr(4, 2);
	
	if(parseInt(hh, 10) < 0 || parseInt(hh, 10) > 23) return false;
	if(parseInt(mi, 10) < 0 || parseInt(mi, 10) > 59) return false;
	if(parseInt(ss, 10) < 0 || parseInt(ss, 10) > 59) return false;

    return true;
}

//숫자에 콤마 표시
function addComma(obj, fLen)
{
    if(event.keyCode == 37 || event.keyCode == 39 ) 
    { 
        return;
    }

    var fLen = fLen || 2; 
    
    var strValue = obj.value.replace(/,|\s+/g,'');
    var strBeforeValue = (strValue.indexOf('.') != -1)? strValue.substring(0,strValue.indexOf('.')) :strValue ;
    var strAfterValue = (strValue.indexOf('.') != -1)? strValue.substr(strValue.indexOf('.'),fLen+1) : '' ;
    
    if(isNaN(strValue))
    {
        alert(strValue.concat('숫자만 입력하십시요.'));
        return false;
    }
    
    var intLast = strBeforeValue.length-1;
    
    var arrValue = new Array;
    var strComma = '';
    
    for(var i=intLast,j=0; i >= 0; i--,j++)
    { 
        if( j !=0 && j%3 == 0) 
        { 
            strComma = ',';
        }
        else
        {
            strComma = '';
        }
        arrValue[arrValue.length] = strBeforeValue.charAt(i) + strComma ;
    }
    
    obj.value= arrValue.reverse().join('') + strAfterValue; 
}


/*******************************************************************************
 * FUNCTION 기능설명 :  	//문자 공백을 없앤다.  
*******************************************************************************/
function f_is_trim(str) 
{
	var strValue = new String(str)
	return strValue.replace(/(^ +)|( +$)/g,'')
}
/*******************************************************************************
 * FUNCTION 기능설명 :  	//문자열이 공백일 경우, 입력받은 문자를 대체 한다. 
*******************************************************************************/
function f_is_nvl(str,chr) 
{
	return (str == "") ? chr : str;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//널값을 체크를 한다.
*******************************************************************************/

//널값을 체크를 한다.
function f_nul_chk(obj,lbl)
{
	if(f_is_trim(obj.val()) == '' )
	{
		alert(lbl + ' 입력 하세요.');
		obj.focus(); 
		return true;   
	}
	return false; 
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//hidden값 널값체크를 한다.
*******************************************************************************/
function f_nul_hidchk(obj,lbl)
{
	if(f_is_trim(obj.val()) == '' )
	{
		alert(lbl + ' 입력 하세요.');
		return true;   
	}
	return false; 
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//중복확인 체크를 한다.
*******************************************************************************/
function f_double_chk(obj,lbl)
{
	if(f_is_trim(obj.val()) == '' )
	{
		alert(lbl + ' 중복확인을 하세요.');
		return true;   
	}
	return false; 
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	/select 널값체크를 한다. 
*******************************************************************************/
function f_list_chk(obj,lbl)
{
	if(f_is_trim(obj.val()) == '' || f_is_trim(obj.val()) == '----' || f_is_trim(obj.val()) == 'ALL')
	{
		alert(lbl + ' 선택 하세요.');
		obj.focus(); 
		return true;   
	}
	return false; 
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//select 널값체크를 한다.
*******************************************************************************/
function f_list_nochk(obj,lbl)
{
	if(f_is_trim(obj.val()) == '')
	{
		alert(lbl + ' 선택 하세요.');
		return true;   
	}
	return false; 
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//길이체크  
*******************************************************************************/
function f_len_chk(obj, lbl, num)
{
	if(f_is_trim(obj.val()).length < num)
	{
		alert(lbl + ' '  + num + '문자 이상 입력하십시오.');
		obj.focus(); 
		return true;   
	}
	return false; 
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//문자 공백을 없앤다.  
*******************************************************************************/
function f_limit_chk(obj, lbl, num)
{
	if(f_is_trim(obj.val()).length > num)
	{
		alert(lbl + ' '  + num + '자 이하 입력하십시오.');
		obj.focus(); 
		return true;   
	}
	return false; 
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//영문과 한글문자 바이트 수를 체크  
*******************************************************************************/
function f_byte_chk(obj, nByte, lbl)
{
	
	var objVal =  obj.val();

	with(Math) 
	{

		var nLength = objVal.length;

		var nCnt = 0;
		var nHan, nTemp;

		
		// 한글 문자수 계산(버림)
		nHan  = nByte / 2;
		nHan = Math.floor(nHan);
		nTemp = nHan;

		if((nByte % 2) > 0) nTemp = nTemp++;

		for (i = 0; i < nLength; i++)
		{
			sTemp = escape(objVal.substring(i, i+1));

			if(sTemp.substring(1,2) == "u" ) nCnt += 2;
			else nCnt += 1;
		}

		if  (nCnt > nByte) 
		{
			alert(lbl + ' 한글 ' + nHan + ' 자, 영문 ' + nByte + ' 자 이내로 입력하십시오. ');
			obj.focus(); 
			return true;   
		} 
		return false;
	}
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//숫자를 체크를 한다.
*******************************************************************************/
function f_is_int(obj, lbl)
{
	var str1 = obj.val();
	var nLen = obj.val().length; 
	
	for(var i = 0; i <  nLen; i++)
	{
		if(str1.charAt(i) < '0' || str1.charAt(i) > '9')
		{
			alert( lbl + ' 숫자만 입력할 수 있습니다.' );
			obj.focus();
			return true;
		}
	}
	return false;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//숫자가 아닐시 값을 제거한다.
*******************************************************************************/
function check_number(obj)
{
   if( !( (event.keyCode >= 37 && event.keyCode<=57) || (event.keyCode >= 96 && event.keyCode <= 105)
         || event.keyCode == 8  || event.keyCode == 9)  ){
           alert("숫자만 입력해주세요.");
           event.returnValue=false;
		   obj.value = "";
      } 
 }

/*******************************************************************************
 * FUNCTION 기능설명 :  	//숫자를 체크하여 true or false 결과만 리턴한다.
 *******************************************************************************/
function f_is_int2(value)
{
	var str1 = value;
	var nLen = value.length;	
	
	for(var i = 0; i <  nLen; i++)
	{
		if(str1.charAt(i) < '0' || str1.charAt(i) > '9')
		{
			return true;
		}
	}
	return false;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//double 숫자를 체크를 한다.  
*******************************************************************************/
function f_is_num(obj, lbl)
{
	var str1 = obj.value;
	var nLen = obj.value.length; 
	var cLen = 0;

	for(var i = 0; i <  nLen; i++)
	{
		if((str1.charAt(i) < '0' || str1.charAt(i) > '9') && str1.charAt(i) != '.')
		{
			alert( lbl + ' 숫자와 소수점만 입력할 수 있습니다.' );
			obj.focus();
			return true;
		}
		else if(str1.charAt(i) == '.')
		{
			cLen ++;
			if(cLen > 1)
			{
				alert( lbl + ' 숫자 형식이 잘못 되었습니다. ' );
				obj.focus();
				return true;
			}
		}
	}
	return false;
}

/*******************************************************************************
 * FUNCTION 기능설명 : 숫자외 모든 문자를 제거하여 리턴
*******************************************************************************/
function f_is_only_num(str)
{
	return str.replace(/[^0-9]/g, '');
}
/*******************************************************************************
 * FUNCTION 기능설명 :  	//영문만 가능
 *******************************************************************************/
function f_is_engch(obj, lbl)
{
	var str1 = obj.value;
	var nLen = obj.value.length; 
	
	for(var i = 0; i <  nLen; i++)
	{
		if (str1.charAt(i) <'a' || str1.charAt(i) > 'z')
		{
			alert( lbl + ' 영소문자만 입력 가능합니다 ');
			obj.focus();
			return true;
		}
	}
	return false;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//영문과 숫자만 가능
*******************************************************************************/
function f_is_hanch(obj, lbl)
{
	var str1 = obj.value;
	var nLen = obj.value.length; 
	
	for(var i = 0; i <  nLen; i++)
	{
		if ((str1.charAt(i) < '0' || str1.charAt(i) > '9') && (str1.charAt(i) <'a' || str1.charAt(i) > 'z'))
		{
			alert( lbl + ' 영문자와 숫자만 입력 가능합니다 ');
			obj.focus();
			return true;
		}
	}
	return false;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//영문과 숫자만 가능.  
*******************************************************************************/
function f_is_hanch2(obj, lbl)
{
	var str1 = obj.value;
	var nLen = obj.value.length; 
	
	for(var i = 0; i <  nLen; i++)
	{
		if ((str1.charAt(i) < '0' || str1.charAt(i) > '9') && (str1.charAt(i) <'a' || str1.charAt(i) > 'z')
		&& !(str1.charAt(i) =='!' || str1.charAt(i) =='@' || str1.charAt(i)=='$' || str1.charAt(i)=='%' || str1.charAt(i)=='^' || str1.charAt(i)=='&' || str1.charAt(i)=='*'))
		{
			alert( lbl + ' 영문자와 숫자만 입력 가능합니다 \n단, 특수기호는 !,@,$,%,^,&,*만 사용할 수 있습니다. ');
			obj.focus();
			return true;
		}
	}
	return false;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//영문과 숫자 혼합으로 써야 가능.  
*******************************************************************************/
function f_is_mixingch(obj, lbl)
{
	var str1 = obj.value;
	var nLen = obj.value.length; 
	
	var varDigit = 0;
      var varAlpha = 0;

	for(var i = 0; i <  nLen; i++)
	{
		if (str1.charAt(i) >= '0' && str1.charAt(i) <= '9')
      		varDigit = 1;
		else if (str1.charAt(i) >= 'a' && str1.charAt(i) <= 'z')
     			varAlpha = 1;
		else if ((str1.charAt(i) < '0' || str1.charAt(i) > '9') && (str1.charAt(i) <'a' || str1.charAt(i) > 'z'))
		{
			alert( lbl + ' 영소문자와 숫자만 입력 가능합니다');
			obj.focus();
			return true;
		}
	}

	if((varDigit + varAlpha) < 2)
	{
		alert( lbl + ' 숫자와 영문소문자 조합으로 사용해야 합니다.');
		obj.focus();
		return true;
	}
	return false;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  		//영문문자, 숫자, 특수문자 혼합으로 써야 가능
*******************************************************************************/
function f_is_specialch(obj, lbl)
{
	var str1 = obj.value;
	var nLen = obj.value.length; 
	
	var varDigit = 0;
      var varAlpha = 0;
	var varSpecial = 0;
	
	for(var i = 0; i <  nLen; i++)
	{
		if (str1.charAt(i) >= '0' && str1.charAt(i) <= '9')
      		varDigit = 1;
		else if (str1.charAt(i) >= 'a' && str1.charAt(i) <= 'z')
     			varAlpha = 1;
		else if (str1.charAt(i) =='!' || str1.charAt(i)=='@' || str1.charAt(i)=='$' || str1.charAt(i)=='%' || str1.charAt(i)=='^' || str1.charAt(i)=='&' || str1.charAt(i)=='*')
			varSpecial = 1;
		else if ((str1.charAt(i) < '0' || str1.charAt(i) > '9') && (str1.charAt(i) <'a' || str1.charAt(i) > 'z'))
		{
			alert( lbl + ' 영소문자와 숫자만 입력 가능합니다\n단, 특수기호는 !,@,$,%,^,&,*만 사용할 수 있습니다.');
			obj.focus();
			return true;
		}
	}

	if((varDigit + varAlpha) < 2)
	{
		alert( lbl + ' 숫자와 영문소문자 조합으로 사용해야 합니다.\n단, 특수기호는 !,@,$,%,^,&,*만 사용할 수 있습니다.');
		obj.focus();
		return true;
	}
	else if(varSpecial < 1)
	{
		alert(lbl + "의 특수문자는 !,@,$,%,^,&,* 만 사용 가능합니다.");
		obj.focus();
		return true;
	}

	return false;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//영문문자, 숫자, 특수문자 혼합으로 사용가능 (선택) 
*******************************************************************************/
function f_is_specialchSel(obj, lbl)
{
	var str1 = obj.value;
	var nLen = obj.value.length; 
	
	var varDigit = 0;
      var varAlpha = 0;
	var varSpecial = 0;
	
	for(var i = 0; i <  nLen; i++)
	{
		if (str1.charAt(i) >= '0' && str1.charAt(i) <= '9')
      		varDigit = 1;
		else if (str1.charAt(i) >= 'a' && str1.charAt(i) <= 'z')
     			varAlpha = 1;
		else if (str1.charAt(i) =='!' || str1.charAt(i)=='@' || str1.charAt(i)=='$' || str1.charAt(i)=='%' || str1.charAt(i)=='^' || str1.charAt(i)=='&' || str1.charAt(i)=='*')
			varSpecial = 1;
		else if ((str1.charAt(i) < '0' || str1.charAt(i) > '9') && (str1.charAt(i) <'a' || str1.charAt(i) > 'z'))
		{
			alert( lbl + ' 영소문자와 숫자 및 \n특수기호는 !,@,$,%,^,&,*만 사용할 수 있습니다.');
			obj.focus();
			return true;
		}
	}

	return false;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//영문문자, 숫자, 특수문자 혼합으로 사용가능 (선택)  
*******************************************************************************/
function f_is_specialchSel4google(obj, lbl)
{
	var str1 = obj.value;
	var nLen = obj.value.length; 
	
	var varDigit = 0;
      var varAlpha = 0;
	var varSpecial = 0;
	
	for(var i = 0; i <  nLen; i++)
	{
		if (str1.charAt(i) >= '0' && str1.charAt(i) <= '9')
      		varDigit = 1;
		else if (str1.charAt(i) >= 'a' && str1.charAt(i) <= 'z')
     			varAlpha = 1;
		else if (str1.charAt(i) =='!' || str1.charAt(i)=='@' || str1.charAt(i)=='$' || str1.charAt(i)=='%' || str1.charAt(i)=='^' || str1.charAt(i)=='&' || str1.charAt(i)=='*')
			varSpecial = 1;
		else if ((str1.charAt(i) < '0' || str1.charAt(i) > '9') && (str1.charAt(i) <'a' || str1.charAt(i) > 'z'))
		{
			//alert( lbl + ' 영소문자와 숫자 및 \n특수기호는 !,@,$,%,^,&,*만 사용할 수 있습니다.');
			//obj.focus();
			//return true;
		}
	}
	
	return varDigit+varAlpha+varSpecial;
	/*
	
	if (varDigit+varAlpha+varSpecial>2){
		return 3;
	}
	else if (varDigit+varAlpha+varSpecial>1){
		return 2;
	}		

	return true;
	*/
}	

/*******************************************************************************
 * FUNCTION 기능설명 :  	 //비밀번호 체크
*******************************************************************************/
  function CreateRatePasswdReq()
  {
  	var frm00	=	document.frmJoin;
  	
  	var obj = document.frmJoin.p_pwd.value;
  	var nLen = obj.length; 

    var min_passwd_len = 6;
    var passwdKey = "Passwd";
    var emailKey = "Email";
    var nameKey = "Name";
    var useridKey = "Userid";	    

//alert("!");
    
    
  	if (obj.length < min_passwd_len) {
    		if (obj.length > 0) {
    		document.getElementById("pwdReate").src = "/images/user/member/pwsafety01.gif";
    		document.getElementById("pwdReate").alt = "너무 짧음";
		} else {
	    	document.getElementById("pwdReate").src = "/images/user/member/pwsafety00.gif";
	    	document.getElementById("pwdReate").alt = "분류되지 않음";
		}
	} else {
		passwd 	= frm00.p_pwd.value;
		passwd  = escape(passwd);

		name	= escape(frm00.p_name.value);
		email	= escape(frm00.p_email1.value);
		userid	= escape(frm00.p_userid.value);			
			
		var params = passwdKey + "=" + passwd + "&" +
		emailKey + "=" + email + "&" +
		nameKey + "=" + name + "&" +
		useridKey + "=" + userid + "&";
		
		//alert(params);
		var parts = params.split("&");
		var r_num	=	f_is_specialchSel4google(frm00.p_pwd," ");
		
		if (passwd==name || passwd==email || passwd==userid){
    		document.getElementById("pwdReate").src = "/images/user/member/pwsafety02.gif";
    		document.getElementById("pwdReate").alt = "안전하지 않음";
  		}else if (r_num>=3){
    		document.getElementById("pwdReate").src = "/images/user/member/pwsafety05.gif";
    		document.getElementById("pwdReate").alt = "강력함";
    		//alert("강력함");    
  		}else if (r_num==2){
    		document.getElementById("pwdReate").src = "/images/user/member/pwsafety04.gif";
    		document.getElementById("pwdReate").alt = "적합함";
    		//alert("강력함");    	    		
		}else{
    		document.getElementById("pwdReate").src = "/images/user/member/pwsafety03.gif";
    		document.getElementById("pwdReate").alt = "유효함";			
		}
	}	    
  }		

  /*******************************************************************************
   * FUNCTION 기능설명 :  	//아이디와 비밀번호 체크
  *******************************************************************************/
function f_is_idcheck(id, pwd, nlen, lbl1, lbl2)
{
	var p = id.value.length;
     	var j = pwd.value.length;	
  	if ( p > nlen && j > nlen)
	{
		for (var i1=0 ; i1 < (p-2) ; i1++) 
		{		
			for (var i=0 ; i < (j-2) ; i++)
			{
				if (id.value.substring(i1,i1+3) == pwd.value.substring(i,i+3)){
					alert(lbl1 + "와 " + nlen + "자이상 동일한 " + lbl2 + "는 사용하실 수 없습니다.");
					pwd.focus();
					return true;				
				}			
			}
		}
	}
     	return false;
}
/*******************************************************************************
 * FUNCTION 기능설명 :  	//공백문자를 체크를 한다.
*******************************************************************************/
function f_is_inval(obj, lbl)
{
	var invalid = " "; // 빈칸을 방지하기 위해 " " 안에 공백을 넣었습니다. 		
	if(obj.value.indexOf(invalid) > -1)
	{
		alert( lbl + '빈칸은 입력 하실 수 없습니다.');
		obj.focus();
		return true;
	}
	return false;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//체크박스를 멀티 선택이 안 되도록
*******************************************************************************/
function f_no_multi(obj, ind)
{
	if(typeof(obj.length) != "undefined")
	{
		for(i = 0, k = obj.length; i < k; i++)
		{
			if(ind != i)
			{
				eval("obj[" +  i + "].checked" +  " = 0");
			}
		}
	}
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//해당 select 객체 Clear  
*******************************************************************************/
function objClear(objcls)
{
	if (objcls.type == "select-one")
	{
		var lens = objcls.length
		for(var k = 0; k< lens; k++) objcls.options[0] = null;
	}
	else objcls.value = "";
	return;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//해당 select 객체 disabled = true
*******************************************************************************/
function objDisabled(obj)
{
	obj.disabled = true;
	return;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//해당 select 객체 disabled = fal  
*******************************************************************************/
function objEnabled(obj)
{
	obj.disabled = false;
	return;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//마우스 커서
*******************************************************************************/
function f_mouse_on(obj)
{
	obj.style.cursor='hand'
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//마우스 커서가 out
*******************************************************************************/
function f_mouse_out(obj)
{
	obj.style.cursor='default'
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	// 주민등록번호 체크  
*******************************************************************************/
function f_peop_no_chk(s) 
{
	if( s.charAt(6) == 1 || s.charAt(6) == 2 )
	{
		if( s.charAt(12) == 
			(( 11 - ((s.charAt(0)*2+s.charAt(1)*3+s.charAt(2)*4
						+s.charAt(3)*5+s.charAt(4)*6+s.charAt(5)*7
						+s.charAt(6)*8+s.charAt(7)*9+s.charAt(8)*2
						+s.charAt(9)*3+s.charAt(10)*4+s.charAt(11)*5)
						% 11)))%10)
			return true; 
	} 
	return false; 
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//사업자등록 번호를 체크를 한다.
*******************************************************************************/
function f_co_no_chk(obj1, obj2, obj3, lbl)
{
	var strNumb = obj1.value + obj2. value + obj3.value;
	if(strNumb.length != 10)
	{
		alert(lbl + '가 잘못되었습니다.');
		obj1.focus();
		return true;
	}

	sumMod        =        0;
	sumMod        +=        parseInt(strNumb.substring(0,1));
	sumMod        +=        parseInt(strNumb.substring(1,2)) * 3 % 10;
	sumMod        +=        parseInt(strNumb.substring(2,3)) * 7 % 10;

	sumMod        +=        parseInt(strNumb.substring(3,4)) * 1 % 10;
	sumMod        +=        parseInt(strNumb.substring(4,5)) * 3 % 10;

	sumMod        +=        parseInt(strNumb.substring(5,6)) * 7 % 10;
	sumMod        +=        parseInt(strNumb.substring(6,7)) * 1 % 10;
	sumMod        +=        parseInt(strNumb.substring(7,8)) * 3 % 10;
	sumMod        +=        Math.floor(parseInt(strNumb.substring(8,9)) * 5 / 10);
	sumMod        +=        parseInt(strNumb.substring(8,9)) * 5 % 10;
	sumMod        +=        parseInt(strNumb.substring(9,10));

	if (sumMod % 10  !=  0)
	{
		alert(lbl + '가 잘못되었습니다.');
		obj1.focus();
		return true;
	}
	return false;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//이메일을 체크를 한다. 
*******************************************************************************/
function f_is_email(obj,lbl) 
{
	var str = obj.value;
	if(!str.match(/^(\S+)@(\S+)\.(\S+)/g))
	{
		alert( lbl + ' 형식이 잘못되었습니다. 확인을 하세요.');
		obj.focus();
		return true;
	}
	return false;	
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//전화번호 체크를 한다.
*******************************************************************************/
function f_is_tel(obj, lbl)
{
	var str = obj.value;

	if(!str.match(/^[0-9]{2,3}-[0-9]{3,4}-[0-9]{3,4}$/g))
	{
		alert(lbl + " 형식이 다릅니다.");
		obj.focus();
		return true;
	}
	return false;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//핸드폰번호를 체크를 한다.  
*******************************************************************************/
function f_is_mob(obj, lbl)
{
	var str = obj.value;

	if(!str.match(/^(010|011|016|017|018|019)-[0-9]{3,4}-[0-9]{3,4}$/g))
	{
		alert(lbl + " 형식이 다릅니다.");
		obj.focus();
		return true;
	}
	return false;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  		//날자를 체크를 한다.
*******************************************************************************/
function useFormatDate(oldString, newSeperator)
{
	var rExp = new RegExp("[.|/|\\\\|-]", "gi");
	var newString=oldString.replace(rExp, newSeperator);

	rExp = new RegExp("/+", "gi");
	newString = newString.replace(rExp, newSeperator);

	rExp = new RegExp("\\s", "gi");
	newString = newString.replace(rExp, "");
	return newString;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//년월일을 던져주면 날자를 체크를 한다.  
*******************************************************************************/
function IsDate(strDate) 
{
	var errNum = 0;
	
	strDate = useFormatDate(strDate, '-');

	var arrDate = strDate.split('-');

	if (arrDate.length < 3)  return false;
	else 
	{

		var y = arrDate[0];
		var m = arrDate[1];
		var d = arrDate[2];

		if (d.length == 1)  d = '0' + d
		if (m.length == 1) m = '0' + m
		if (y.length == 2) 
		{
			if (y > 49)  y = '19' + y
			else  y = '20' + y
			
		} 

		if (d.length != 2 || m.length != 2 || y.length != 4)  return false;
		

		//check the values
		if (isNaN(d) || d<0 || d.indexOf(',')!=-1 || d.indexOf('.')!=-1 || d.indexOf('-')!=-1) errNum = 1;
		
		if (isNaN(m) || m<0 || m.indexOf(',')!=-1 || m.indexOf('.')!=-1 || m.indexOf('-')!=-1) errNum = 1;
		
		if (isNaN(y) || y<0 || y.indexOf(',')!=-1 || y.indexOf('.')!=-1 || y.indexOf('-')!=-1) errNum = 1;
		
		if (m<1 || m>12) errNum = 1;
		
		if (d<1 || d>31) errNum = 1;
			
		if (y<1900 || y>2079) errNum = 1;
		
		//check months with 30 days
		if (m==4 || m==6 || m==9 || m==11)
		{
			if (d==31) errNum=1;
		}
		// february, leap year
		if (m==2)
		{
			// feb
			var feb=parseInt(y/4)
			if (isNaN(feb)) errNum=1;
			if (d>29) errNum=1;
			if (d==29 && ((y/4)!=parseInt(y/4))) errNum=1;
			
		}
		if (errNum != 0) return false;
		
	}
	return true;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  		//실제로 날짜를 체크를 한다.
*******************************************************************************/
function f_is_date(obj, lbl)
{
	var nLen = obj.value.length;
	var nowDate = new Date();
	var nowYear = nowDate.getYear();
	var nowMonth = nowDate.getMonth() + 1;
	if(nowMonth < 10) nowMonth = '0' + nowMonth;

	var nowDate = nowDate.getMonth();
	var result;
	
	var sYear = "";
	var sMonth = "";
	var sDay = "";

	//숫자체크를 한다.
	if(f_is_int(obj, lbl)) return false;

	switch (nLen)
	{
		case 4://월일
			sMonth = obj.value.substring(0, 2);
			sDay = obj.value.substring(2, 4);
			strDate = nowYear + '-' + sMonth + '-' + sDay;
			result = IsDate(strDate);
			break;
		case 6://년월
			sYear = obj.value.substring(0, 4);
			sMonth = obj.value.substring(4, 6);
			strDate = sYear + '-' + sMonth + '-' + nowMonth;
			result = IsDate(strDate);
			break;
		case 8://년월일
			sYear = obj.value.substring(0, 4);
			sMonth = obj.value.substring(4, 6);
			sDay = obj.value.substring(6, 8);
			strDate = sYear + '-' + sMonth + '-' + sDay;
			result = IsDate(strDate);
			break;
		default:
			result = false;
			break;
	}
	
	if(!result)
	{
		alert(lbl + ' 날짜 형식이 잘못되었습니다.');
		obj.focus();
		return true;
	}
	else return false;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  		//플래쉬 삽입을 한다.
*******************************************************************************/
function f_is_flash(src, w, h) 
{
	html = '';
	html += '<object type="application/x-shockwave-flash" classid="clsid:d27cdb6e-ae6d-11cf-96b8-444553540000" codebase="http://fpdownload.macromedia.com/pub/shockwave/cabs/flash/swflash.cab#version=8,0,0,0" id="param" width="'+w+'" height="'+h+'">';
	html += '<param name="movie" value="'+src+'">';
	html += '<param name="quality" value="high">';
	html += '<param name="bgcolor" value="#ffffff">';
	html += '<param name="wmode" value="transparent">';
	html += '<param name="menu" value="false">';
	html += '<param name="swliveconnect" value="true">';
	html += '<embed src="'+src+'" quality=high bgcolor="#ffffff" menu="false" width="'+w+'" height="'+h+'" swliveconnect="true" id="param" name="param" type="application/x-shockwave-flash" pluginspage="http://www.macromedia.com/go/getflashplayer"><\/embed>';
	html += '<\/object>';
	document.write(html);
}

/*******************************************************************************
 * FUNCTION 기능설명 :  		//table 디스플레이 정리
*******************************************************************************/
function setDisplay(obj, gubun)
{
	//상위 테이블
	if(typeof(obj.length) == 'undefined')
	{
		document.getElementsByName(obj)[i].style.display = gubun;
	}
	else
	{
		for(i = 0, j = document.getElementsByName(obj).length; i < j; i++)
		{
			document.getElementsByName(obj)[i].style.display = gubun;
		}
	}
	
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	 //파일 업로드 허용검사
*******************************************************************************/
function f_is_file(obj, lbl)
{
	
	var objFile = obj.value;
	var result = false;
	if(objFile == '') return false;
	
	objFile = objFile.substring(objFile.lastIndexOf(".") + 1);
	objFile = objFile.toUpperCase();
	
	fileAllowed = new Array();
	fileAllowed = ["JPG", "GIF", "BMP", "PDF", "PNG", "TIF", "AI", "XLS", "XLSX", "DOC", "DOCX", "PPT", "PPTX", "GUL", "HWP", "TXT"];
	
	for(i = 0; i < fileAllowed.length; i++)
	{
		if(objFile == fileAllowed[i])
		{
			result = true;
			break;
		}
	}

	if(!result)
	{
		alert(lbl + objFile + ' 파일 업로드가 불가능 합니다.\n 가능한 파일 확장자는 jpg/gif/bmp/pdf/png/tif/ai/xls/xlsx/doc/docx/ppt/pptx/gul/hwp/txt 입니다.');
		obj.focus();
		return true;
	}
	else return false;

}

/*******************************************************************************
 * FUNCTION 기능설명 :  	//HTML Form TextField의 값을 HTML Form Select로 추가하는 함수
*******************************************************************************/
function addTextToOptions(data, select)
{
    select.options[select.options.length] = new Option(data, data);  
    return false;
    
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	 //달력창 팝업 (셀렉트박스)  
*******************************************************************************/
function openCalendar(wname,fname,e)
{
	var opn=window.open(wname,fname,"width=195, height=260, left="+e.screenX+", top="+e.screenY+", resizable=no, toolbar=no, scrollbars=no");
	opn.focus();
	
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	 //오늘부터 뺀  달의  날짜  가져오기
*******************************************************************************/
function getDateAdd(m_year, m_month, m_day) {

	var vn_day1 = new Date(); // 현재시간 가져오기
	var now = new Date(vn_day1.getYear() + m_year, vn_day1.getMonth() + m_month, vn_day1.getDate() + m_day);
    var year = now.getYear(); // 년도 가져오기
    var month = (now.getMonth()+1); // 월 가져오기 (+1)
    if(month < 10){
       month = '0'+month;
    }
    var date = now.getDate(); // 날짜 가져오기
    if(date < 10){
       date = '0'+date;
    }
    var day = year+'-'+month+'-'+date;
    return day;

}

/*******************************************************************************
 * FUNCTION 기능설명 :  	 //오늘  날짜  가져오기
*******************************************************************************/
function getNowDate(v_gubun) {
	var now = new Date(); // 현재시간 가져오기
    var year = now.getYear(); // 년도 가져오기
    var month = now.getMonth()+1; // 월 가져오기 (+1)
    if(v_gubun == ""){
    	v_gubun = "-";
    }
    if(month < 10){
       month = '0'+month;
    }
    var date = now.getDate(); // 날짜 가져오기
    if(date < 10){
       date = '0'+date;
    }
    var day = year + v_gubun + month + v_gubun +date;
    return day;

}

/*******************************************************************************
 * FUNCTION 기능설명 :  	 //주민등록번호 포커스 이동
*******************************************************************************/
function nextFocus(sFormName,sNow,sNext)
{
	var sForm = 'document.'+ sFormName +'.'
	var oNow = eval(sForm + sNow);

	if (typeof oNow == 'object')
	{
		if ( oNow.value.length == oNow.maxLength)
		{
			var oNext = eval(sForm + sNext);

			if ((typeof oNext) == 'object')
				oNext.focus();
		}
	}
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	 // 다음 필드로 포커스 이동
*******************************************************************************/
function goNextFocus(arg,len,nextname) 
{
    if(arg.value.length == len)
    {
        nextname.focus();
        return;
    }
}



/*******************************************************************************
 * FUNCTION 기능설명 :  	 //정해진 자릿수 체크
*******************************************************************************/
function f_fix_chk(obj, lbl, num)
{
	if(f_is_trim(obj.value).length != num)
	{
		alert(lbl + ' '  + num + '자리 문자로 입력하십시오.');
		obj.focus(); 
		return true;   
	}
	return false; 
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	 // 쿠키값 setting
*******************************************************************************/
function setCookie(name, value, expiredays){ 
	var todayDate = new Date();
	todayDate.setDate( todayDate.getDate() + expiredays );
	document.cookie = name + "=" + escape( value ) + "; path=/; expires=" + todayDate.toGMTString() + ";"
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	 // 쿠키값 get
*******************************************************************************/	
function getCookie(name){
	var nameOfCookie = name + "=";
	var x = 0;
	while (x <= document.cookie.length){
		var y = (x+nameOfCookie.length);
		if (document.cookie.substring( x, y ) == nameOfCookie){
			if ((endOfCookie=document.cookie.indexOf( ";", y )) == -1)
				endOfCookie = document.cookie.length;
			return unescape(document.cookie.substring( y, endOfCookie ));
		}
		x = document.cookie.indexOf( " ", x ) + 1;
		if (x == 0)
			break;
	} 
	return "";
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	 //윈도우 오픈
*******************************************************************************/	
function windowOpwn(v_url, openName, v_width, v_height, v_scrolling, v_resize)
{
	
	var winl = (screen.width - v_width)  / 2; 
	var wint = (screen.height - v_height) / 2;
	var win;
	win = window.open(v_url, openName , "toolbar=no,location=no, directories=no,status=no,menubar=no, width=" + v_width + "px, height=" + v_height + "px, left=" + winl + "px, top=" + wint + "px, scrollbars= " + v_scrolling + ", resizable=" + v_resize); 
	
	win.focus(); 
}


//문자열에서 공백(Space)를 제거한다.
function EraseSpace(pStr) {
	var reg = /\s+/g;
	var strTemp  = pStr.replace( reg, '');
	return strTemp;
}

//왼쪽 트림
function LTrim(str) {
	//alert("function LTrim("+str+")");
	var count = str.length;
	var len = count;
	var st = 0;

	while ((st < len) && (str.charAt( st )   <= ' ')) {
		st++;
	}

	return ((st > 0) || (len < count)) ? str.substring(st, len) : str ;
}

//오른쪽 트림
function RTrim(str) {
	//alert("function RTrim("+str+")");
	var count = str.length;
	var len = count;
	var st = 0;

	while ((st < len) && (str.charAt(len - 1) <= ' ')) {
		len--;
	}

	return ((st > 0) || (len < count)) ? str.substring(st, len) : str ;
}

//왼쪽 오른쪽 트림
function Trim(str) {
	return LTrim(RTrim(str));
}

var UrlStr = "";
function setURL(val) {
	UrlStr = val;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  	 //윈도우 오픈
*******************************************************************************/	
function addcomma(str){
	str = new String(str);
	var len = str.length;
	var s1 = "",s2 = "";
	
	if(len <= 3){
		return str;
	}else{
		for(i = len-1 ; i >= 0; i--){
			s1 += str.charAt(i);
		}
			

		for(i = len-1 ; i >= 0; i--){
			s2 += s1.charAt(i);
			if(i % 3 == 0 && i != 0) s2 += ",";
		}
		return s2;
	}
}



function replaceStr(str, find, replace)
{
	var pos = 0;
	pos = str.indexOf(find);

	while(pos != -1)
	{
		pre_str = str.substring(0, pos);
		post_str = str.substring(pos + find.length, str.length);
		str = pre_str + replace + post_str;
		pos = str.indexOf(find);
	}
	return str;
}

/**
문자를 포맷 형식으로 바꾼다. 
formatter ##.## ##,## ##/## ##-## 포멧 형식
val
align 'L' or 'R' 기준
이종협
2005.05.24
**/
function setFormat(formatter, val, align) {
	var rtnStr = "";
	var forLng = 0;
	var valLng = 0;

	forLng = formatter.length;
	valLng = val.length;

	if(align == "L") {
		j = 0;
		for(i = 0 ; forLng > i ; i++) {
			if(formatter.substring(i, i+1) == "#") {
				rtnStr += val.substring(j, j+1);
				j++;
			} else {
				rtnStr += formatter.substring(i, i+1);
			}
			if(valLng == j) break;
		}
	} else if(align == "R") {
		j = valLng;
		for(i = forLng ; i > 0 ; i--) {
			if(formatter.substring(i-1, i) == "#") {
				rtnStr = val.substring(j-1, j) + rtnStr;
				j--;
			} else {
				rtnStr = formatter.substring(i-1, i) + rtnStr;
			}
			if(j == 0) break;
		}
	}
	return rtnStr;
}

/*******************************************************************************
 * FUNCTION 기능설명 :  로그인 화면으로 이동
*******************************************************************************/
function goLogin(){
	location.href = "/home/login/login_page.do";		
}



/*********
 * 
 * 일반사용자 페이지에서 팝업으로 기술자/업체 홈페이지 띄우는 경우
 * @param url
 */
function winpopup(v_reurl)
{	
	var v_url = "/home/sub_main_popup.do";
	windowOpwn(v_url+"?reurl="+v_reurl, "submain", 920, 720, "yes", "no")
}



  function moveFocus(num,fromform,toform)
  {
      var str = fromform.value.length;
      if(str == num) {
  	    toform.focus();
  	    toform.select();
  	}
  	return;
  }


function isNumberCheck(obj)
{
    var tmp;
    tmp = obj;
    if (tmp.value == "" || tmp.value == null) {
    } else {
    	if (tmp.value > '000' && tmp.value <= '999') {
    	} else {
    	    alert("숫자만 가능합니다.");
    	    tmp.value="";
    	}
    }
}


function setCookie( name, value, expiredays ) {
	var todayDate = new Date();
		todayDate.setDate( todayDate.getDate() + expiredays );
		document.cookie = name + "=" + escape( value ) + "; path=/; expires=" + todayDate.toGMTString() + ";"
}


function setDefaultImage(imgobj,imgobj2, gb) {

	switch(gb)	// default image도 에러가 날 경우 무한루프 방지
	{
		case "popupzone":
			if(imgobj.src.search("banner01") > -1)
				return;
		break;
		
		case "edulst010":
			if(imgobj.src.search("noname0121") > -1)
				return;
		break;
			
	}
	
	imgobj.src = imgobj2; 
	return;
	
}


function fileset(sid, fid) {		
	$("#"+sid).html("<input type=\"file\" name=\""+$("#"+fid).attr("name")+"\" id=\""+fid+"\">");
}




var var_number = /[^0-9]/gi; 
var var_numEng = /[^0-9a-z]/gi; 

function checkNum(obj)  // 숫자만 입력
{
	var obj_value = obj.value;

	if(obj_value != ""){
		if (var_number.test(obj_value) == true) {
			obj.value = obj_value.replace(var_number,"");
		} 
	}
}

function checkNumEng(obj)  // 숫자와 영문만 입력
{
	var obj_value = obj.value;

	if(obj_value != ""){
		if (var_numEng.test(obj_value) == true) {
			obj.value = obj_value.replace(var_numEng,"");
		} 
	}
}

function comma(str) {	//콤마찍기
    str = String(str);
    return str.replace(/(\d)(?=(?:\d{3})+(?!\d))/g, '$1,');
}	

function FormParam(obj){	
	var values = "";
	$(obj).each(function(){			
		values = $(this).serialize();			
	});
	return values;
}

function checkObjEmpty(obj){
	var values = obj;
	
	if(obj==null || obj==undefined){
		values = "";
	}		 
	return values;
}

if (typeof(AXConfig) != 'undefined' && typeof(AXConfig.AXGrid) != 'undefined') AXConfig.AXGrid.fitToWidthRightMargin = -1;
/**
 * 그리드 생성
 */
function createGrid(axConfig) {
	var AXISJ_CONFIG = {
		targetID: ''
		, sort: true
		, colHeadTool: false
		, fitToWidth: true
		//, colGroup: {}
		, remoteSort: false
		, colHeadAlign : "center"
		, height: '650'
		, body        : {
            onclick: function(){
            }
			/* ondblclick 선언하면 onclick 이벤트가 0.25 초 지연 발생 됩니다. 주의 하시기 바람니다. */
            , ondblclick: function(){
                //toast.push(Object.toJSON({ "event": "dblclick", "index": this.index, "r": this.r, "c": this.c, "item": this.item }));
            	//onDblClickRow(this.item.listgr_cd , this.item.list_cd);
            }
            , addClass: function(){
                if(this.index % 2 == 0){
                    return "blue";
                }else{
                    return "white";
                }
            },
            onchangeScroll: function(){
            }
        }
        , page: {
            display: false,
            paging: false,
            status:{formatter: null}
        },
        emptyListMSG: globalNoDataMsg, // common_css.jsp에서 전달 받은 변수.
        pageCountMSG: 'page(s)',
        listCountMSG: 'Total : <b>{listCount}</b>',
	};
	
	var axGrid = new AXGrid();
	var config = $.extend(AXISJ_CONFIG, axConfig);
	axGrid.setConfig(config);
	
	return axGrid;
}

/**
 * 권한조회
 */
function getAuthListAll(){
	$.ajax({
		url : "/mng/common/commonCode_list.do",
		type : "post" ,
		data : "pVal=auth",
		dataType : "json" , 
		timeout : 10000,
		success : function(result){    			    			
			$("#authr_Cd").append("<option value=''>:: ALL ::</option>");
			for(var i=0;i<result.list.length;i++){
				$("#authr_Cd").append("<option value='"+result.list[i].authrCd+"'>"+result.list[i].authrNm+"</option>");
			}
			
		},
		error:function(request, status, error){
			alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
		}
	});
}


/**
 * 권한조회
 */
function getAuthList(){
	$.ajax({
		url : "/mng/common/commonCode_list.do",
		type : "post" ,
		data : "pVal=auth",
		dataType : "json" , 
		timeout : 10000,
		success : function(result){    			    			    			
			for(var i=0;i<result.list.length;i++){
				$("#authr_Cd").append("<option value='"+result.list[i].authrCd+"'>"+result.list[i].authrNm+"</option>");
			}
			
		},
		error:function(request, status, error){
			alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
		}
	});
}

/**
 * 지점조회
 */
function getBrchList(){
	$.ajax({
		url : "/mng/common/commonCode_list.do",
		type : "post" ,
		data : "pVal=brch",
		dataType : "json" , 
		timeout : 10000,
		success : function(result){    			    			    			
			for(var i=0;i<result.list.length;i++){
				$("#brch_Cd").append("<option value='"+result.list[i].brchCd+"'>"+result.list[i].brchNm+"</option>");
			}
			
		},
		error:function(request, status, error){
			alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
		}
	});
}

/**
 * 지점조회
 */
function getBrchListAll(){
	$.ajax({
		url : "/mng/common/commonCode_list.do",
		type : "post" ,
		data : "pVal=brch",
		dataType : "json" , 
		timeout : 10000,
		success : function(result){    			  
			$("#brch_Cd").append("<option value=''>:: ALL ::</option>");
			for(var i=0;i<result.list.length;i++){
				$("#brch_Cd").append("<option value='"+result.list[i].brchCd+"'>"+result.list[i].brchNm+"</option>");
			}
			
		},
		error:function(request, status, error){
			alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
		}
	});
}

/**
 * 기준년월 조회
 */
function getRptYmList(){
	$.ajax({
		url : "/mng/common/commonCode_list.do",
		type : "post" ,
		data : "pVal=rptym",
		dataType : "json" , 
		timeout : 10000,
		success : function(result){    			    			
			for(var i=0;i<result.list.length;i++){
				$("#rpt_Ym").append("<option value='"+result.list[i].rptYm+"'>"+result.list[i].rptYmNm+"</option>");
			}
			
		},
		error:function(request, status, error){
			alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
		}
	});
}

/**
 * 국가 조회
 */
function getCntryList(){
	$.ajax({
		url : "/mng/common/commonCodeListData.do",
		type : "post" ,
		data : "upperCd=700",
		dataType : "json" , 
		timeout : 10000,
		success : function(result){    			    			
			for(var i=0;i<result.list.length;i++){
				$("#cntry_Cd").append("<option value='"+result.list[i].code+"'>"+result.list[i].cdName+"</option>");
			}
			
		},
		error:function(request, status, error){
			alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
		}
	});
}

/**
 * 국가 조회
 */
function getCntryListAll(){
	$.ajax({
		url : "/mng/common/commonCodeListData.do",
		type : "post" ,
		data : "upperCd=700",
		dataType : "json" , 
		timeout : 10000,
		success : function(result){    			    			
			$("#cntry_Cd").append("<option value=''>:: ALL ::</option>");
			for(var i=0;i<result.list.length;i++){
				$("#cntry_Cd").append("<option value='"+result.list[i].code+"'>"+result.list[i].cdName+"</option>");
			}
			
		},
		error:function(request, status, error){
			alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
		}
	});
}


/**
 * AXModal height 적용
 */
function setAXModalHeight(modal, height) {
	var winID = modal.winID;
	
	$('#' + winID).on('load', function(e) {
		$('#' + winID + '_box').css('height', height);
		$('#' + winID + '').css('height', height);
		var contentHeight = height - $('#' + winID).contents().find('.head').outerHeight() - 30;
		$('#' + winID).contents().find('.popCont').css('overflow-y', 'scroll');
		$('#' + winID).contents().find('.popCont').css('height', contentHeight);
	});
}

/**
 * AXGrid 날짜 포멧
 * 사용법 : 
 *   var colGroup = [
 *   	{key:'birthDt', label:'생년월일', width:'100', align:'center', formatter:function() {return dateFormatter(this);}}
 * @dependancy moment.js
 */
function dateFormatter(item) {
	//debugger
	var value = item[item.key];
	
	if (typeof(value) == 'undefined') {
		value = item.value;
	}
	try {
		if (moment(value).isValid() == true) {
			value = moment(value).format('YYYY-MM-DD');
		}
	} catch(e){}
	return value;
}


/**
 * child form element 값을 제거
 * <input ... data-preserve="Y" /> 인 값들은 제거하지 않음
 */
function removeChildValues(obj) {
	obj.find('input[type=hidden]').each(function() {
		if ($(this).data('preserve') == 'Y') return;
		$(this).val('');
	});
	obj.find('input[type=text]').each(function() {
		if ($(this).data('preserve') == 'Y') return;
		$(this).val('');
	});
	obj.find('input[type=checkbox]').each(function() {
		if ($(this).data('preserve') == 'Y') return;
		$(this).prop('checked', false);
	});
	obj.find('input[type=radio]').each(function() {
		if ($(this).data('preserve') == 'Y') return;
		$(this).prop('checked', false);
	});
	obj.find('select').each(function() {
		if ($(this).data('preserve') == 'Y') return;
		$(this).val($(this).prop('defaultSelected'));
	});
}

function downloadFile(physical, original) {
	if ($('iframe[name=downloadFrame]').length != 1) {
		$('iframe[name=downloadFrame]').remove();
		$('<iframe id="downloadFrame" name="downloadFrame" style="display:none;" />').appendTo('body');
	}
	var form = $('<form action="/mng/common/filedownload.do" method="post" target="downloadFrame" />');
	$('<input type="hidden" name="physical" />').val(physical).appendTo(form);
	$('<input type="hidden" name="original" />').val(original).appendTo(form);
	form.appendTo('body');
	form.submit();

}

function dateFormat(value) {	
	try {
		value = moment(value).format('YYYY-MM-DD');
	} catch(e){}
	return value;
}

function bzrFormat(value) {	
	try {
		if(value.length > 5 ) {
			value  = value.substring(0,3)+"-"+value.substring(3,5)+"-"+value.substring(5,value.length);	        
	    }			
	} catch(e){}
	return value;
}

var common	= {
		string: {
			getByte: function(s){
				// 캐릭터셋이 utf16인 경우 한글을 2바이트로 처리함
				//for(b=i=0; c=s.charCodeAt(i++); b+=c>>11?3:c>>7?2:1);
				for(b=i=0; c=s.charCodeAt(i++); b+=c>>11?2:c>>7?2:1);
				return b;
			}
		
			/**
			 * 2018-08-18 장원
			 * 정규식함수 추가
			 * 
			 * // 숫자형체크(true or false)
			 * var result = common.string.isNum(999);
			 * 
			 * // 날짜형식체크(true or false)
			 * var result = common.string.isDate('2018-01-01'); // 20180101도 정상처리됨
			 * 
			 * // 강제숫자변환(기본 메세지)
			 * common.string.replaceNum($('input[name="P_BD_TITL"]'));
			 * 
			 * // 강제숫자변환(커스텀 메세지)
			 * common.string.replaceNum($('input[name="P_BD_TITL"]'), '이메세지가 출력됩니다.');
			 * 
			 * // 강제숫자변환(메세지 없음)
			 * common.string.replaceNum($('input[name="P_BD_TITL"]'), false);
			 * 
			 * */
		
			,isNum: function(str){
				return /^[0-9]*$/g.test(str.val());
			}
			,isFloat: function(str){
				return /^([0-9])*([0-9].{0,1}[0-9]+){0,1}$/g.test(str.val());
			}
			,isKor: function(str){
				return /^[ㄱ-ㅎ가-힣]*$/g.test(str.val());
			}
			,isEngEmpty: function(str){
				return /^[A-Za-z0-9- -@]*$/g.test(str.val());
			}
			,isEng: function(str){
				return /^[A-Za-z0-9]*$/g.test(str.val());
			}
			,isDate: function(str){
				str = str && String(str);
				if(str && str.length == 8){
					str = str.substring(0,4) + '-' + str.substr(4,2) + '-' + str.substr(6,2);
				}
				return !isNaN(new Date(str).getFullYear());
			}
			,replaceNum: function($ele, errMsg){
				$ele.on('keyup', function(){
					if(common.string.isNum($(this).val()) == false){
						if(errMsg !== false) dhtmlx.alert(errMsg || '숫자만 입력 가능합니다.');
						$(this).val($(this).val().replace(/[^0-9]/g, ''));
						$(this).focus();
					}
				});
			}
			,replaceKor: function($ele, errMsg){
				$ele.on('keyup', function(){
					if(common.string.isKor($(this).val()) == false){
						console.log(errMsg);
						if(errMsg !== false) dhtmlx.alert(errMsg || '한글만 입력 가능합니다.');
						$(this).val($(this).val().replace(/[^ㄱ-ㅎ가-힣]/g, ''));
						$(this).focus();
					}
				});
			}
			,replaceEng: function($ele, errMsg){
				$ele.on('keyup', function(){
					if(common.string.isEng($(this).val()) == false){
						if(errMsg !== false) dhtmlx.alert(errMsg || '영문 + 숫자만 입력 가능합니다.');
						$(this).val($(this).val().replace(/[^A-Za-z0-9]/g, ''));
						$(this).focus();
					}
				});
			}
		}		
}