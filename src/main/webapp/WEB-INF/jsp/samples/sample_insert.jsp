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

			//데이타 조회
			$("#form1").ajaxForm({
            	type:"post",
            	url:"/samples/insertExecute.do",
            	async: false,
                dataType: 'JSON',
            	success: function(result){				

    				if(result.resultCode == "true"){
    					//성공
    					alert(result.resultMsg);
    					
    					//부모창 새로고침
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
		
		
		
		
	</script>
</head>
<body>
	<!-- /popup -->
	<div class="popup">
		<div class="head">등록화면</div>
		<div class="popCont">
		<!-- ############################################################ -->
		<!-- Coding Area Start -->
			
			
			
			
			<form name="form1" id="form1" method="post" action="/samples/insert.do">
			
				<table class="tableWrap">
					<colgroup>
						<col width="20%" />
						<col width="*" />
					</colgroup>
					<tbody>
						<tr>
							<th class="center">아이디<font color="red">*</font></th>
							<td>
								<input class="AXInput" type="text" name="id" id="id" maxlength="20" style="width:90%" value=""/>														
							</td>
						</tr>
					  	<tr>
							<th class="center">이름<font color="red">*</font></th>
							<td>
								<input class="AXInput" type="text" name="name" id="name" maxlength="20" style="width:90%" value=""/>														
							</td>
						</tr>
						<tr>
							<th class="center">나이<font color="red">*</font></th>
							<td>					
								<input class="AXInput" type="text" name="age" id="age" maxlength="3" style="width:90%" value=""/>														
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