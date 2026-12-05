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
			
		});
	
		
		//저장
		function whenSubmit(){
			
			if(!$("#custFsNm").val()){
				alert("영문이름(FirstName)을 입력하세요!");
				$("#custFsNm").focus();
				return;
			}
			
			if(!$("#custLsNm").val()){
				alert("영문이름(LastName)을 입력하세요!");
				$("#custLsNm").focus();
				return;
			}
			
			if(!$("#s_cntry_cd").val()){
				alert("영문주소국가를 선택하세요!");
				$("#s_cntry_cd").focus();
				return;
			}
			
			if(!$("#osaAdr").val()){
				alert("영문주소를 입력하세요!");
				$("#osaAdr").focus();
				return;
			}
			
			if(!$("#birthDt").val()){
				alert("생년월일을 입력하세요!");
				$("#birthDt").focus();
				return;
			}

			//데이타 수정
			$("#form1").ajaxForm({
            	type:"post",
            	url:"/report/eng/psnrUpdateExecute.do",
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
		
		//영문주소 변경
		function convertEng(targetIds){
			
			//변경대상 파라미터 (파라미터name prefix가 반드시 _eng_로 시작되어야 함)
			var param = "";
			var tartidArr = targetIds.split(":");
			if(tartidArr != null && tartidArr.length > 0){
				for(var i = 0; i < tartidArr.length; i++){
					param += "_eng_" + tartidArr[i] + "=" + $("#" + tartidArr[i]).val() + "&";
				}
				param = param.substring(0, param.length -1);
				
				$.ajax({
					url: '/mng/common/convert_hangultoeng.do'
					, type: 'post'
					, data: param
					, success: function(data) {
						
						$.each(data, function(key, value){
							key = key.replace("_eng_", "");
							$("#" + key).val(value);
						});
						
					}	
					, error: function(data) {
						alert("서버접속이 원활 하지 않습니다!");
					}	
				});
			}
		}
	</script>
</head>
<body>	<!-- /popup -->
	<div class="popup">
		<div class="head">수정화면</div>
		<div class="popCont">
			<!-- ############################################################ -->
			<!-- Coding Area Start -->
		
		
		
		
			<form name="form1" id="form1" method="post" action="/samples/update.do">
				<input type="hidden" name="pageNum" id="pageNum" value="${rmap.param.pageNum }" />
				<input type="hidden" name="rptYm" id="rptYm" value="${rmap.param.rptYm }" />
				<input type="hidden" name="rptTrtyDscd" id="rptTrtyDscd" value="${rmap.param.rptTrtyDscd }" />
				<input type="hidden" name="cntryCd" id="cntryCd" value="${rmap.param.cntryCd }" />
				<table class="tableWrap">
					<colgroup>
						<col width="20%" />
						<col width="*" />
					</colgroup>
					<tbody>
						<tr>
							<th class="center">고객번호<font color="red">*</font></th>
							<td>
								<input class="AXInput" type="text" name="custNo" id="custNo" value="${dmap.cust_no }" maxlength="20"  style="width:30%"  readonly="readonly"/>														
							</td>
						</tr>
					  	<tr>
							<th class="center">영문이름(FirstName)<font color="red">*</font></th>
							<td>
								<input class="AXInput" type="text" name="custFsNm" id="custFsNm" value="${dmap.cust_fs_nm }" maxlength="20" style="width:80%"/>	
								<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="convertEng('custFsNm:');return false;">영문변환</button>														
							</td>
						</tr>
						<tr>
							<th class="center">영문이름(LastName)<font color="red">*</font></th>
							<td>
								<input class="AXInput" type="text" name="custLsNm" id="custLsNm" value="${dmap.cust_ls_nm }" maxlength="20" style="width:80%"/>		
								<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="convertEng('custLsNm:');return false;">영문변환</button>													
							</td>
						</tr>
						<tr>
							<th class="center">영문주소국가<font color="red">*</font></th>
							<td>														
								<input type="text" name="s_cntry_cd" id="s_cntry_cd" value="${dmap.osa_adr_cntry_cd }" class="AXInput W50" readonly/>&nbsp;
								<input type="text" name="s_cntry_nm1" id="s_cntry_nm1" value="${dmap.osa_adr_cntry_nm }" class="AXInput W100" />&nbsp;
								<a href="#" onclick="$('#s_cntry_nm').val('');searchComCntry('pop1');return false;"><img src="/images/common/btn_search.gif"></a>&nbsp;								
								<input type="hidden" name="s_cntry_nm" id="s_cntry_nm" value="${dmap.osa_adr_cntry_nm }" class="AXInput W100" />&nbsp;
							</td>
						</tr>
						<tr>
							<th class="center">영문주소<font color="red">*</font></th>
							<td>					
								<input class="AXInput" type="text" name="osaAdr" id="osaAdr" value="${dmap.osa_adr }" maxlength="170" style="width:80%" />		
								<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="convertEng('osaAdr:');return false;">영문변환</button>													
							</td>
						</tr>	
						<tr>
							<th class="center">생년월일<font color="red">*</font></th>
							<td>					
								<input class="AXInput" type="text" name="birthDt" id="birthDt" value="${dmap.birth_dt }" maxlength="8" style="width:20%" numberOnly/>														
							</td>
						</tr>
						<tr>
							<th class="center">납세자번호</th>
							<td>					
								<input class="AXInput" type="text" name="tinNO" id="tinNO" value="${dmap.tin_no }" maxlength="8" style="width:40%"/>														
							</td>
						</tr>	
					</tbody>
				</table>
	
	
				<div class="btnWrap">								
					<button class="AXButton Blue" type="button" onclick="whenSubmit();">
						<!-- 저장 -->
						<spring:message code='button.save' />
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