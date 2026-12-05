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
		
		if(f_nul_chk($("#code"), "[코드]를")){
			return ;
		}
		if(f_byte_chk($("#code"), 80, "[코드]는")){
			return ;
		}
		
		if(f_nul_chk($("#cdName"), "[코드명]를")){
			return ;
		}
		if(f_byte_chk($("#cdName"), 200, "[코드명]은")){
			return ;
		}
		
		if(!confirm("<spring:message code='common.save.msg' />")){
			return;
		}
		
		$.ajax({
			url: $("#writeForm").attr("action"),
			type : "post",
			dataType : "json",
			data : $("#writeForm").serialize(),
			timeout : 10000,
			success : function(result){				

				if(result.resultCode == "true"){
					alert(result.resultMsg);
					goList();	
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
    	
    });
    
	function goList(){
		$("#writeForm").attr({
			action 	: "<c:url value='/system/listCode/sub_list.do'/>",
			target	: "_self",
			method	: "post"
		}).submit();
	}
	
//]]>
</script>
</head>

<body>

	<!-- /popup -->
	<div class="popup">
		<div class="head">코드 수정				
		</div>
		<div class="popCont">
		
		
			<form name="writeForm" id="writeForm" method="post" action="/system/listCode/sub_update.do">
			<input type="hidden" name="upperCd" id="upperCd" value="${resultView.upperCd}"/>					
			<input type="hidden" name="cdLvl" id="cdLvl" value="${resultView.cdLvl}"/>
			<input type="hidden" name="code" id="code" value="${resultView.code}"/>
			
			<!----- /tableWrap ----->
			<table class="tableWrap">
			<colgroup>
				<col width="20%" />
				<col width="*" />
			</colgroup>
			<tbody>
				
				<tr>
					<th class="center">상위코드<font color="red">*</font></th>
					<td>
						${resultView.upperCd}												
					</td>
				</tr>
			  	<tr>
					<th class="center">상위코드명<font color="red">*</font></th>
					<td>
						${resultView.upperNm}														
					</td>
				</tr>
				<tr>
					<th class="center">코드<font color="red">*</font></th>
					<td>
						${resultView.code}														
					</td>
				</tr>
			  	<tr>
					<th class="center">코드명<font color="red">*</font></th>
					<td>
						<input class="AXInput" type="text" name="cdName" id="cdName" maxlength="200" style="width:50%" value="${resultView.cdName}"/>														
					</td>
				</tr>
				<tr>
					<th class="center">사용여부<font color="red">*</font></th>
					<td>					
						<input type="checkbox"  name="isuse" id="isuse" value="Y" <c:if test="${resultView.isuse eq 'Y'}">checked</c:if> />
					</td>
				</tr>	
				<tr>
					<th class="center">기타1</th>
					<td>
						<input class="AXInput" type="text" name="etc1" id="etc1" maxlength="200" style="width:50%" value="${resultView.etc1}"/>														
					</td>
				</tr>
				<tr>
					<th class="center">기타2</th>
					<td>
						<input class="AXInput" type="text" name="etc2" id="etc2" maxlength="200" style="width:50%" value="${resultView.etc2}"/>														
					</td>
				</tr>
				<tr>
					<th class="center">기타3</th>
					<td>
						<input class="AXInput" type="text" name="etc3" id="etc3" maxlength="200" style="width:50%" value="${resultView.etc3}"/>														
					</td>
				</tr>
				<tr>
					<th class="center">기타4</th>
					<td>
						<input class="AXInput" type="text" name="etc4" id="etc4" maxlength="200" style="width:50%" value="${resultView.etc4}"/>														
					</td>
				</tr>
				<tr>
					<th class="center">기타5</th>
					<td>
						<input class="AXInput" type="text" name="etc5" id="etc5" maxlength="200" style="width:50%" value="${resultView.etc5}"/>														
					</td>
				</tr>																																
			</tbody>
		</table>
			<!----- //tableWrap ----->

			<!----- /btnWrap ----->
			<div class="btnWrap">								
				<button class="AXButton Blue" type="button" onclick="submitForm();" id="btn_save"><spring:message code='button.update' /></button>
			
				<button class="AXButton Sky" type="button" onclick="goList();" id="btn_reset"><spring:message code='button.list' /></button>
				
				<button class="AXButton Gray" type="button" onclick="parent.myModal.close();" id="btn_close"><spring:message code='button.close' /></button>
			</div>
			<!----- //btnWrap ----->
			</form>

		</div>
	</div>
	<!-- //popup -->

</body>
</html>