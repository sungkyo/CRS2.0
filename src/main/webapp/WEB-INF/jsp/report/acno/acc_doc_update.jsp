<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
	<!-- Resource 영역 -->
	<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
	
	<!-- Page Script 영역 -->
	<script type="text/javascript">

	var _MODAL1 = new AXModal();
		//JQuery Ready
		$(document).ready(function() {
			//console.log("JQuery Ready!");	
			
		}); 
		
		//저장
		function whenSubmit(){
			
			if(!$("#msg_no").val()){
				alert("보고서 식별번호를 입력하세요!");
				$("#msg_no").focus();
				return;
			} 
			//alert($("#msg_no").val().length);
			if($("#cntry_cd").val()=="US"){
				if($("#msg_no").val().length!=33){
					alert("올바른 보고서 식별번호를 입력하세요!");
					$("#msg_no").focus();
					return;
				}
			}else{
				if($("#msg_no").val().length!=36){
					alert("올바른 보고서 식별번호를 입력하세요!");
					$("#msg_no").focus();
					return;
				}
			}
			if(!$("#msg_no").val()){
				alert("문석  식별번호를 입력하세요!");
				$("#msg_no").focus();
				return;
			}

			if($("#cntry_cd").val()=="US"&&$("#rpt_dcm_no").val().length!=42){
				alert("올바른 보고서 식별번호를 입력하세요!");
				$("#rpt_dcm_no").focus();
				return;
			}
			if($("#cntry_cd").val()!="US"&&$("#rpt_dcm_no").val().length!=45){
				alert("올바른 보고서 식별번호를 입력하세요!");
				$("#rpt_dcm_no").focus();
				return;
			}
			
			if(!$("#act_idno").val()){
				alert("계좌 식별번호를 입력하세요!");
				$("#act_idno").focus();
				return;
			}
 
			 

			//데이타 수정
			$("#form1").ajaxForm({
            	type:"post",
            	url:"/report/acno/docUpdateExecute.do",
            	async: false,
                dataType: 'JSON',
            	success: function(result){				

    				if(result.resultCode == "true"){
    					//성공
    					alert(result.resultMsg);
    					
    					//부모창 새로고침(현재페이지 새로고침)
    					parent.whenSubmit($("#pageNum").val());
    					
    					//모달닫기
    					parent._MODAL1.close();
    				}else{
    					//실패
    					alert(result.resultMsg);
    				}
            	}
            });
            $("#form1").submit();
		}
		
	 
 
	</script>
</head>
<body>
	<!-- /popup -->
	<div class="popup">
		<div class="head">수정화면</div>
		<div class="popCont">
			<!-- ############################################################ -->
			<!-- Coding Area Start -->
		
		
		
		
		<form name="searchForm" id="searchForm" method="post" action="">
			<input type="hidden" name="pop" id="pop" value="N"/>
			<input type="hidden" name="modal_name" id="modal_name" value="_MODAL1"/>
			<input type="hidden" name="pVal" id="pVal" value=""/>
			<input type="hidden" name="sCntryCdNm" id="sCntryCdNm" value=""/>
		</form>
			<form name="form1" id="form1" method="post" action="/samples/update.do"> 
				<input type="hidden" name="rpt_ym" id="rpt_ym" value="${rmap.param.rpt_ym }" />
				<input type="hidden" name="rpt_trty_dscd" id="rpt_trty_dscd" value="${rmap.param.rpt_trty_dscd }" />
				<input type="hidden" name="cntry_cd" id="cntry_cd" value="${rmap.param.cntry_cd }" />
				<input type="hidden" name="cust_no" id="cust_no" value="${rmap.param.cust_no }" />
				<input type="hidden" name="acc_no" id="acc_no" value="${rmap.param.acc_no }" />
				<table class="tableWrap">
					<colgroup>
						<col width="20%" />
						<col width="*" />
					</colgroup>
					<tbody>
						<tr>
							<th class="center">고객<font color="red">*</font></th>
							<td colspan='3'> ${rmap.param.cust_nm } ( ${rmap.param.cust_no } ) 													
							</td>
						</tr>
						<tr>
							<th class="center">계좌번호<font color="red">*</font></th>
							<td colspan='3'> ${rmap.param.acc_no } 													
							</td>
						</tr>
						<tr>
							<th class="center">보고서 식별번호<font color="red">*</font>
							</th>
							<td colspan='3'>
								<input class="AXInput" type="text" name="msg_no" id="msg_no" value="${dmap.msg_no }" maxlength="36" style="width:80%"/>
												<div>MessageRefId 보고서 식별번호</div>		
								<div> (보고기준일자(8)-GIIN 등(19)-수취국국가코드(2)-보고서일련번호(4))</div>	
								<div> 예) 20200528_01PBK4.99999.SL.410_CA_0002</div>													
							</td>
						</tr>
						<tr>
							<th class="center">(수정)보고서 식별번호<font color="red">*</font>
							</th>
							<td colspan='3'>
								<input class="AXInput" type="text" name="amn_msg_no" id="amn_msg_no" value="${dmap.amn_msg_no }" maxlength="36" style="width:80%"/>
												<div>MessageRefId 보고서 식별번호</div>		
								<div> (보고기준일자(8)-GIIN 등(19)-수취국국가코드(2)-보고서일련번호(4))</div>	
								<div> 예) 20200528_01PBK4.99999.SL.410_CA_0002</div>													
							</td>
						</tr>
						<tr>
							<th class="center">문서식별번호<font color="red">*</font></th>
							<td colspan='3'>	
								<input class="AXInput" type="text" name="rpt_dcm_no" id="rpt_dcm_no" value="${dmap.rpt_dcm_no }" maxlength="45" style="width:80%"/>		
								<div>DofRefId 문서식별번호</div> 	
								<div> 예) 20200528_01PBK4.99999.SL.410_CA_0002_FIDoc001_2</div>														
							</td>
						</tr>
						<tr>
							<th class="center">(수정)문서식별번호<font color="red">*</font></th>
							<td colspan='3'>	
								<input class="AXInput" type="text" name="amn_dcm_no" id="amn_dcm_no" value="${dmap.amn_dcm_no }" maxlength="45" style="width:80%"/>		
								<div>DofRefId 문서식별번호</div> 	
								<div> 예) 20200528_01PBK4.99999.SL.410_CA_0002_FIDoc001_2</div>														
							</td>
						</tr>
						<tr>
							<th class="center">계좌식별번호<font color="red">*</font></th>
							<td>				
								<input class="AXInput" type="text" name="act_idno" id="act_idno" value="${dmap.act_idno }" maxlength="4" style="width:20%"/>		
							</td>
							<th class="center">(수정)계좌식별번호<font color="red">*</font></th>
							<td>				
								<input class="AXInput" type="text" name="amn_act_idno" id="amn_act_idno" value="${dmap.amn_act_idno }" maxlength="4" style="width:20%"/>		
							</td>
						</tr>
					</tbody>
				</table>
	
	
				<div class="btnWrap">								
					<!-- button class="AXButton Blue" type="button" onclick="whenSubmit();"> 
						<spring:message code='button.save' />
					</button -->
					<button class="AXButton Gray" type="button" onclick="parent._MODAL1.close();return false;">
						<!-- 닫기 -->
						<spring:message code='button.close' />
					</button>
				</div>
			</form>




			<!-- //Coding Area End -->
			<!-- ############################################################ -->
		</div>
	</div>
	<!-- //popup -->

</body>
</html>