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
			
			/*
			if($("#bs_cust_no").val() == ""){
				alert("대표고객을 지정 하세요!");
				searchBsCust();
				return;
			}
			*/

			//데이타 조회
			$("#form1").ajaxForm({
            	type:"post",
            	url:"/ready/smpr/bscust/updateExecute.do",
            	async: false,
                dataType: 'JSON',
            	success: function(result){				

    				if(result.resultCode == "true"){
    					//성공
    					alert(result.resultMsg);
    					
    					//부모창 새로고침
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
		
		
		//대표고객 조회
		function searchBsCust(){
			
			window.open('', 'searchBsCust','width=600, height=550, location=no, menubar=no, resizable=no, toolbar=no');
			$("#form1").attr({
				action:"/ready/smpr/bscust/list.do",				
				method:"post",				
				target:"searchBsCust"				
			});
			$("#form1").submit();
		}
		
		//대표고객 삭제
		function deleteBsCust(){
			$("#bs_cust_no").val("");
			$("#bs_cust_nm").val("");
		}
		
		//대표고객 지정
		function selectCust(snp, cust_no, cust_nm){
			$("#bs_cust_no").val(cust_no);
			$("#bs_cust_nm").val(cust_nm);
		}
		
		
		
	</script>
</head>
<body>
	<!-- /popup -->
	<div class="popup">
		<div class="head">대표고객 정보등록</div>
		<div class="popCont">
		<!-- ############################################################ -->
		<!-- Coding Area Start -->
			
			
			
			
			<form name="form1" id="form1" method="post" action="/ready/smpr/bscust/update.do">
				<input type="hidden" name="s_tab_cust_knd" id="s_tab_cust_knd" value="${rmap.param.s_tab_cust_knd }" />
				<input type="hidden" name="snp" id="snp" value="${rmap.param.snp }" />
				<input type="hidden" name="cust_no" id="cust_no" value="${rmap.param.cust_no }" />
			
				<table class="tableWrap">
					<colgroup>
						<col width="20%" />
						<col width="*" />
					</colgroup>
					<tbody>
					  	<tr>
							<th class="center">대표고객<font color="red">*</font></th>
							<td>
								<input type="text" name="bs_cust_no" id="bs_cust_no" value="${dmap.bs_cust_no }" class="AXInput W80" readonly/>&nbsp;
								<input type="text" name="bs_cust_nm" id="bs_cust_nm" value="${dmap.bs_cust_nm }" class="AXInput W100" readonly/>&nbsp;
								<a href="#" onclick="searchBsCust('Y');return false;"><img src="/images/common/btn_search.gif"></a>&nbsp;
								<button class="AXButtonSmall Gray" type="button" onclick="deleteBsCust();">삭제</button>														
							</td>
						</tr>
						<tr>
							<th class="center">비고</th>
							<td>					
								<input class="AXInput" type="text" name="rmk" id="rmk" maxlength="150" style="width:90%" value="${dmap.rmk }"/>														
							</td>
						</tr>	
					</tbody>
				</table>
	
				<div class="btnWrap">								
					<button class="AXButton Blue" type="button" onclick="whenSubmit();return false;">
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