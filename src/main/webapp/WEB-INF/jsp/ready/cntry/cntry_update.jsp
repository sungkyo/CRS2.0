<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
	<!-- Resource 영역 -->
	<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
	
	<!-- Page Script 영역 -->
	<script type="text/javascript">
	
		//JQuery Ready
		$(document).ready(function() {
			//console.log("JQuery Ready!");
			
			//보고년월 선택
			$("#rpt_trty_dscd").val("${dmap.rpt_trty_dscd}");
			
		});
	
		
		//저장
		function whenSubmit(){
			
			if($("#rpt_trty_dscd").val() == ""){
				alert("보고조약구분을 선택 하세요!");
				$("#rpt_trty_dscd").focus();
				return;
			
			}else if($("#use_yn").val() == ""){
				alert("사용구분을 선택 하세요!");
				$("#use_yn").focus();
				return;
			}
			
			$("#rmk").val($.trim($("#rmk").val()));


			//데이타 수정
			$("#form1").ajaxForm({
            	type:"post",
            	url:"/ready/cntry/updateExecute.do",
            	async: false,
                dataType: 'JSON',
            	success: function(result){				

    				if(result.resultCode == "true"){
    					//성공
    					alert(result.resultMsg);
    					
    					//부모창 새로고침(현재페이지 새로고침)
    					parent.whenSubmit();
    					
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
		
		
		//삭제
		function whenDelete(){

			if(confirm("삭제 하시겠습니까?")){

				//데이타 삭제
				$("#form1").ajaxForm({
	            	type:"post",
	            	url:"/ready/cntry/deleteExecute.do",
	            	async: false,
	                dataType: 'JSON',
	            	success: function(result){				
	
	    				if(result.resultCode == "true"){
	    					//성공
	    					alert(result.resultMsg);
	    					
	    					//부모창 새로고침(1페이지로 이동)
	    					parent.whenSubmit(1);
	    					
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
		}
		
		
	</script>
</head>
<body>
	<!-- /popup -->
	<div class="popup">
		<div class="head">보고조약별 국가 수정</div>
		<div class="popCont">
		<!-- ############################################################ -->
		<!-- Coding Area Start -->
			
			
			
			
			<form name="form1" id="form1" method="post" action="/ready/cntry/update.do">
				<input type="hidden" name="cntry_cd" id="cntry_cd" value="${dmap.cntry_cd }" />
				<input type="hidden" name="cntry_nm" id="cntry_nm" value="${dmap.cntry_nm }" />
			
				<table class="tableWrap">
					<colgroup>
						<col width="20%" />
						<col width="*" />
					</colgroup>
					<tbody>
					  	<tr>
							<th class="center">국가<font color="red">*</font></th>
							<td>
								<input type="text" name="s_cntry_cd" id="s_cntry_cd" value="${dmap.cntry_cd }" class="AXInput W50" readonly="readonly"/>&nbsp;
								<input type="text" name="s_cntry_nm" id="s_cntry_nm" value="${dmap.cntry_nm }" class="AXInput W100" readonly="readonly"/>&nbsp;
							</td>
						</tr>
						<tr>
							<th class="center">보고조약구분<font color="red">*</font></th>
							<td>
								<fc:code upperCd="GD_M_DDLG.RPT_TRTY_DSCD" id="rpt_trty_dscd" name="rpt_trty_dscd"  cssClass="AXSelect" style="width:100px;" firstOption="<option value=\"\">:: 선택 ::</option>" />													
							</td>
						</tr>
						<tr>
							<th class="center">사용구분<font color="red">*</font></th>
							<td>					
								<select id="use_yn" name="use_yn" class="AXSelect" style="width:100px;" >
									<option value="">:: 선택 ::</option>
									<option value="Y" ${dmap.use_yn eq 'Y' ? 'selected' : '' }>Y</option>
									<option value="N" ${dmap.use_yn eq 'N' ? 'selected' : '' }>N</option>
								</select>													
							</td>
						</tr>	
						<tr>
							<th class="center">비고</th>
							<td>					
								<input class="AXInput" type="text" name="rmk" id="rmk" value="${dmap.rmk }" maxlength="150" style="width:90%"/>														
							</td>
						</tr>	
					</tbody>
				</table>
	
				<div class="btnWrap">								
					<button class="AXButton Blue" type="button" onclick="whenSubmit();">
						<!-- 저장 -->
						<spring:message code='button.save' />
					</button>
					<button class="AXButton Red" type="button" onclick="whenDelete();">
						<!-- 삭제 -->
						<spring:message code='button.delete' />
					</button>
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