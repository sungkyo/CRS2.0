<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
<script type="text/javascript">
//<![CDATA[
	function submitForm(){
		
		if(f_nul_chk($("#empNo"), "[사원번호]를")){
			return ;
		}
		if(f_nul_chk($("#empNm"), "[사원명]을")){
			return ;
		}
		
		if(f_nul_chk($("#loginPwd"), "[패스워드]를")){
			return ;
		}
		
		if(f_nul_chk($("#authrCd"), "[권한]을")){
			return ;
		}
		
		if(f_nul_chk($("#email"), "[이메일]를")){
			return ;
		}
		
		if(!confirm("<spring:message code='common.save.msg' />")){
			return;
		}
		
		$("#brchCd").val($("#brch_Cd").val());
		$("#empStat").val($("#emp_Stat").val());
		
		$.ajax({
			url: $("#writeForm").attr("action"),
			type : "post",
			dataType : "json",
			data : $("#writeForm").serialize(),
			timeout : 10000,
			success : function(result){				

				if(result.resultCode == "true"){
					alert(result.resultMsg);
					parent.fnObj.emptyList();
					parent.myModal.close();	
				}else if(result.resultCode == "same"){
					alert(result.resultMsg);
				}else{
					alert(result.resultMsg);
				}
				
			},
			error:function(request, status, error){
				alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
			}
		}); 		 
	}
    jQuery(document.body).ready(function() {
    	//getBrchList();
    	/**
    	 * 권한조회
    	 */
   		$.ajax({
   			url : "/mng/common/commonCode_list.do",
   			type : "post" ,
   			data : "pVal=auth",
   			dataType : "json" , 
   			timeout : 10000,
   			success : function(result){
   				$("#authrCd").append("<option value=''>:: ALL ::</option>");
   				for(var i=0;i<result.list.length;i++){
   					$("#authrCd").append("<option value='"+result.list[i].authrCd+"'>"+result.list[i].authrNm+"</option>");
   				}

   				getBasicInfo();
   			},
   			error:function(request, status, error){
   				alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);
   				getBasicInfo();
   			}
   		});
    });
    
    function getBasicInfo(){
    	var param = {empNo:$('#empNo').val()};
		$.ajax({
			url: '/system/listUsr/update_data.do'
			, type: 'post'
			, data: param
			, success: function(data) {
				if (data.result != 'success') {
					alert('사원정보를 찾을 수 없습니다.');
					parent.myModal.close();
					return;
				}
				
				$("#empNo").val(data.vo.empNo);
		    	$("#emp_No").val(data.vo.empNo);
		    	$("#empNm").val(data.vo.empNm);
		    	$("#emp_Nm").val(data.vo.empNm);
		    	$("#loginPwd").val(data.vo.loginPwd);
		    	
		    	$("#authrCd").val(data.vo.authrCd);
		    	$("#oriAuthrCd").val(data.vo.authrCd);
		    	$("#brch_Cd").val(data.vo.brchCd);
		    	$("#emp_Stat").val(data.vo.empStat);
		    	$("#hdpNo").val(data.vo.hdpNo);					
		    	$("#email").val(data.vo.email);
			}
		});		
    }
    
    function setEmpno(empNo, empNm, brchCd, empStat, hdpNo){
    	$("#empNo").val(empNo);
    	$("#emp_No").val(empNo);
    	$("#empNm").val(empNm);
    	$("#emp_Nm").val(empNm);
    	
    	$("#brch_Cd").val(brchCd);
    	$("#emp_Stat").val(empStat);
    	$("#hdpNo").val(hdpNo);
    }
	 
//]]>
</script>
</head>

<body>

	<!-- /popup -->
	<div class="popup">
		<div class="head">사용자 수정
		</div>
		<div class="popCont">
		
			<form name="writeForm" id="writeForm" method="post" action="/system/listUsr/update.do">					
			<input type="hidden" name="empNo" id="empNo" value="${param.empNo}"/>
			<input type="hidden" name="empNm" id="empNm" value=""/>
			<input type="hidden" name="brchCd" id="brchCd" value=""/>
			<input type="hidden" name="empStat" id="empStat" value=""/>
			<input type="hidden" name="oriAuthrCd" id="oriAuthrCd" value=""/>
			
			<!----- /tableWrap ----->
			<table class="tableWrap">
			<colgroup>
				<col width="20%" />
				<col width="*" />
			</colgroup>
			<tbody>
				
				<tr>
					<th class="center">사원번호<font color="red">*</font></th>
					<td>
						<input class="AXInput" type="text" name="emp_No" id="emp_No" maxlength="50" style="width:50%" value="" readonly />														
					</td>
				</tr>
			  	<tr>
					<th class="center">사원명<font color="red">*</font></th>
					<td>
						<input class="AXInput" type="text" name="emp_Nm" id="emp_Nm" maxlength="200" style="width:50%" value="" readonly />														
					</td>
				</tr>
				<tr>
					<th class="center">패스워드<font color="red">*</font></th>
					<td>					
						<input class="AXInput" type="password" name="loginPwd" id="loginPwd" maxlength="200" style="width:90%" value=""/>
					</td>
				</tr>
				<tr>
					<th class="center">권한<font color="red">*</font></th>
					<td>
						<select name="authrCd" id="authrCd" class="AXSelect"/>														
					</td>
				</tr>
				<tr>
					<th class="center">지점</th>
					<td>
						<select name="brch_Cd" id="brch_Cd" class="AXSelect">
						<c:choose>
							<c:when test="${!empty brchResultList}">
								<c:forEach var="resultList" items="${brchResultList}">
								<option value="${resultList.brchCd}">${resultList.brchNm}</option>	
								</c:forEach>
							</c:when>
						</c:choose>
						</select>														
					</td>
				</tr>
				<tr>
					<th class="center">재직구분</th>
					<td>
						<fc:code upperCd="747" id="emp_Stat" name="emp_Stat" cssClass="AXSelect" style="width:80px;" firstOption="" />														
					</td>
				</tr>
				<tr>
					<th class="center">핸드폰번호</th>
					<td>
						<input class="AXInput" type="text" name="hdpNo" id="hdpNo" maxlength="200" style="width:90%" value=""/>														
					</td>
				</tr>
				<tr>
					<th class="center">이메일<font color="red">*</font></th>
					<td>
						<input class="AXInput" type="text" name="email" id="email" maxlength="200" style="width:90%" value=""/>														
					</td>
				</tr>																																			
			</tbody>
		</table>
			<!----- //tableWrap ----->

			<!----- /btnWrap ----->
			<div class="btnWrap">								
				<button class="AXButton Blue" type="button" onclick="submitForm();" id="btn_save"><spring:message code='button.update' /></button>			
				<button class="AXButton Gray" type="button" onclick="parent.myModal.close();" id="btn_close"><spring:message code='button.close' /></button>
			</div>
			<!----- //btnWrap ----->
			</form>

		</div>
	</div>
	<!-- //popup -->

</body>
</html>