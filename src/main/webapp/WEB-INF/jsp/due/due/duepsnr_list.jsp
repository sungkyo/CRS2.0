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

			//계좌번호 숫자만 입력
	    	$("#s_ac_no").on("keyup keydown", function(e) {
	    		var s_ac_no = ($(this).val()).replace(/[^0-9]/gi, "");
	    		$(this).val(s_ac_no);
	    	});
	    	//계좌번호 조회
			$("#s_ac_no").on('keydown', function(e) {
				if (e.keyCode == 13) {
					whenAccSearch();
				}
			});
			
			
			//포워드요청인지 확인
			fowardInit();
			
		});
		
		//포워드 이동인지 확인
		function fowardInit(){
			//포워드 여부 확인
			var s_issearch = $("#s_issearch").val();
			var isforward = $("#fw_s_isforward").val();
			
			
			if(isforward == "Y"  && s_issearch != "Y"){
				//포워드 이동이라면 페이지 조회
				//whenSubmit();
			}
			
		}
		
		
		//고객번호 조회
		function whenAccSearch(){
			
			if($.trim($("#s_ac_no").val()) == "" && $.trim($("#s_ac_no").val()) == ""){
				alert("계좌번호를 입력 하세요");
				$("#s_ac_no").focus();
				return;
			}
			
			//고객기본정보 조회
			$.ajax({
				url: '/due/due/selectCustNo.do'
				, type: 'post'
				, data: "s_ac_no=" + $.trim($("#s_ac_no").val())
            	, async: false
                , dataType: 'JSON'
				, success: function(cust) {
					
					//console.log("cust", cust);

   					if(cust != null && (typeof cust.cust_no != 'undefined') && cust.cust_no != ""){
   						$("#s_cust_no").val(cust.cust_no);
   						whenSubmit();
   					}else{
						alert("고객정보가 존재 하지 않습니다!");
						$("#s_cust_no").val("");
   						whenSubmit();
   					}
				}	
				, error: function(data) {
					alert("서버접속이 원활 하지 않습니다!");
				}	
			});
		}
			
		
		//조회
		function whenSubmit(){
			
			$("#s_issearch").val("Y");
			$("#form1").attr({
				action:"/due/duepsnr/list.do",				
				method:"post",				
				target:"_self"				
			});
			$("#form1").submit();
		}

		
		//이전페이지
		function whenFoward(){
			
			//파라미터디코딩
			var orgparam = ($("#fw_s_orgparam").val()).dec();
			
			//포워딩페이지 설정
			var s_page_nm = $("#fw_s_page_nm").val(); 
			if(s_page_nm == "DDLG"){
				//실사관리로 이동
				location.href = "/target/user/list.do?s_isforward=Y&" + orgparam;
			}
		}
		
		
		
	</script>
</head>
<body>
	<!-- GNB 영역 -->			
	<%@ include file="/WEB-INF/jsp/include/common_gnb.jsp" %>				
	
	<!-- LNB 영역 -->
	<%@ include file="/WEB-INF/jsp/include/common_lnb.jsp" %>		

	<!-- Content 영역 -->
	<div class="content">
		<!-- 타이틀 영역 -->
		<jsp:include page="/WEB-INF/jsp/include/line_map.jsp" flush="true"/>
		<!-- ############################################################ -->
		<!-- Coding Area Start -->



		<!-- 검색영역 -->
		<form name="form1" id="form1" method="post" action="/due/duepsnr/list.do">
			<input type="hidden" name="s_issearch" id="s_issearch" value="${rmap.param.s_issearch }" />
			
			<input type="hidden" name="s_isforward" id="fw_s_isforward" value="${rmap.param.s_isforward }" />
			<input type="hidden" name="s_orgparam" id="fw_s_orgparam" value="${rmap.param.s_orgparam }" />
			<input type="hidden" name="s_page_nm" id="fw_s_page_nm" value="${rmap.param.s_page_nm }" />
			
			<input type="hidden" name="s_cust_kind" id="s_cust_kind" value="PERSON" />   <%-- 개인 본인확인서: 계좌번호 조회 시 개인(AC_TP 01/03) 분기 --%>
			<input type="hidden" name="s_cust_no" id="s_cust_no" value="${rmap.param.s_cust_no }" />
			<input type="hidden" name="s_cust_nm" id="s_cust_nm" value="${rmap.param.s_cust_nm }" />
			<div class="dueSearchWrap">
				<table class="w100">
					<tr>
					 <td>
						<table>
							<tr>
                                <th>계좌번호조회</th>
                                <td>
                                    <input type="text" name="s_ac_no" id="s_ac_no" value="${rmap.param.s_ac_no }" maxlength="20" class="AXInput W100" title="계좌번호" />&nbsp;
                                </td>
							</tr>
						</table>
					 </td>
					 <td class="middleRight">
					 	<button class="AXButton Blue" type="button" onclick="whenAccSearch();return false;">검색</button>
				 		<c:if test="${rmap.param.s_isforward eq 'Y'}">
					 	<button class="AXButton Blue" type="button" onclick="whenFoward();return false;">이전페이지</button>
				 		</c:if>
					 </td>
					 </tr>
				 </table>
			</div>
		 </form>
		<!-- //검색영역 -->

		<!-- 버튼영역 -->
		 <div>
			<div style="float:right; margin:0px 23px 10px 0;">
				<button class="AXButton Blue" type="button" onclick="whenSave();return false;" 
			 		${((!empty rmap.param.s_due_state) and (rmap.param.s_due_state ne 'CUST_EMPTY')) ? '' : 'disabled'} >
			 		본인확인서 저장
			 	</button>
			</div>
		</div>
		
		<%-- <div>결과 = ${rmap.param.s_due_state}</div> --%>
		<c:choose>
			<c:when test="${rmap.param.s_due_state eq 'PSNR_DUE_INSERT' }">
				<!-- 개인본인확인서 등록 -->
				<jsp:include page="/due/due/psnr/insert.do" flush="false" />
			</c:when>
			<c:when test="${rmap.param.s_due_state eq 'PSNR_DUE_UPDATE' }">
				<!-- 개인본인확인서 수정-->
				<jsp:include page="/due/due/psnr/update.do" flush="false" />
			</c:when>
			<c:when test="${rmap.param.s_due_state eq 'CROP_DUE_INSERT' }">
				<!-- 법인본인확인서 등록 -->
				<jsp:include page="/due/due/crop/insert.do" flush="false" />
			</c:when>
			<c:when test="${rmap.param.s_due_state eq 'CROP_DUE_UPDATE' }">
				<!-- 법인본인확인서 수정-->
				<jsp:include page="/due/due/crop/update.do" flush="false" />
			</c:when>
			<c:otherwise>
				<!-- 본인확인서 템플릿 -->
				<c:if test="${rmap.param.s_due_state eq 'CUST_EMPTY' }">
					<!-- 고객조회 후 고객 정보가 없는경우 메시지 출력 -->
					<script type="text/javascript">
						alert("고객정보가 존재 하지 않습니다!");
					</script>
				</c:if>			
				<jsp:include page="/due/due/psnrblank.do" flush="false" />
			</c:otherwise>
		</c:choose>

		 <div>
			<div align="center">
				<button class="AXButton Blue" type="button" onclick="whenSave();return false;" 
			 		${((!empty rmap.param.s_due_state) and (rmap.param.s_due_state ne 'CUST_EMPTY')) ? '' : 'disabled'} >
			 		본인확인서 저장
			 	</button>
			</div>
		</div>
				
		<!-- //Coding Area End -->
		<!-- ############################################################ -->
	</div>
	<!-- //Content 영역 -->

	<!-- Footer 영역-->
	<%@ include file="/WEB-INF/jsp/include/common_footer.jsp" %>			
</body>
</html>