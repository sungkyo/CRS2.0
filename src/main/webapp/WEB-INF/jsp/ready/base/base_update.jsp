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
			$("#rpt_trty_dscd_nm").val("${dmap.rpt_trty_dscd}");
			$("#rpt_trty_dscd_nm").prop("disabled", true);
			
			
			//통화지정
			$("#crcd_nm").val("USD");
			$("#crcd_nm").prop("disabled", true);
			
			//달력지정
			$("#rmnd_bs_dt").bindDate({align:"left", valign:"top", separator:"-", selectType:"d"});
			$("#rpt_cplt_dt").bindDate({align:"left", valign:"top", separator:"-", selectType:"d"});
			$("#ddlg_st_dt").bindDate({align:"left", valign:"top", separator:"-", selectType:"d"});
			$("#ddlg_nd_dt").bindDate({align:"left", valign:"top", separator:"-", selectType:"d"});
			
			//통화콤마
	    	$("#bs_exrt, #trty_bs_amt_0101, #trty_bs_amt_0102, #trty_bs_amt_0103, #trty_bs_amt_0201, #trty_bs_amt_0202, #trty_bs_amt_0203").on("keyup", function(e) {
	    		$(this).val(($(this).val()).toString().money());
	    	});
			
			//숫자
	    	$("#rpt_ym").on("keyup keydown", function(e) {
	    		
	    		var rpt_ym = ($(this).val()).toString().number().left(6);
	    		if(rpt_ym == "0"){
		    		$(this).val("");
	    		}else{
		    		$(this).val(rpt_ym);
	    		}
	    	});
		});

		
		//저장
		function whenSubmit(){
			
			if($("#rpt_trty_dscd").val() == ""){
				alert("보고조약구분을 선택 하세요!");
				$("#rpt_trty_dscd").focus();
				return;
			
			}else if($.trim($("#rpt_ym").val()) == ""){
				alert("보고년월울 입력 하세요!");
				$("#rpt_ym").focus();
				return;
			
			}else if($.trim($("#rmnd_bs_dt").val()) == ""){
				alert("잔액기준일을 입력 하세요!");
				$("#rmnd_bs_dt").focus();
				return;
			
			}else if($.trim($("#ddlg_st_dt").val()) == ""){
				alert("실사수행기간을 입력 하세요!");
				$("#ddlg_st_dt").focus();
				return;
			
			}else if($.trim($("#ddlg_nd_dt").val()) == ""){
				alert("실사수행기간을 입력 하세요!");
				$("#ddlg_nd_dt").focus();
				return;
			
			}else if($.trim($("#rpt_cplt_dt").val()) == ""){
				alert("보고완료일을 입력 하세요!");
				$("#rpt_cplt_dt").focus();
				return;
			
			}else if($.trim($("#bs_exrt").val()) == ""){
				alert("기준환율을 입력 하세요!");
				$("#bs_exrt").focus();
				return;
			
			}else if($.trim($("#irs_giin_cd").val()) == ""){
				alert("증권금융을 GIIN코드 입력 하세요!");
				$("#irs_giin_cd").focus();
				return;
			
			}else if($.trim($("#ver_no").val()) == ""){
				alert("버전을 입력 하세요!");
				$("#ver_no").focus();
				return;
			
			}else if($.trim($("#prch_tlnm").val()) == ""){
				alert("담당자 전화번호를 입력 하세요!");
				$("#prch_tlnm").focus();
				return;
			}
			

			//데이타 조회
			$("#form1").ajaxForm({
            	type:"post",
            	url:"/ready/base/updateExecute.do",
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
		
		
		//삭제
		function whenDelete(){
			
			if(confirm("삭제 하시겠습니까?")){
				//데이타 삭제
				$("#form1").ajaxForm({
	            	type:"post",
	            	url:"/ready/base/deleteExecute.do",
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
		<div class="head">실사기본정보 수정</div>
		<div class="popCont">
		<!-- ############################################################ -->
		<!-- Coding Area Start -->
			
			
			
			
			<form name="form1" id="form1" method="post" action="/ready/base/update.do">
				<input type="hidden" name="rpt_trty_dscd" id="rpt_trty_dscd" value="${dmap.rpt_trty_dscd }" /><!-- 보고조약구분코드 -->
				<input type="hidden" name="rpt_ym" id="rpt_ym" value="${dmap.rpt_ym }" /><!-- 보고년월코드 -->
				<input type="hidden" name="rprt_clsn_yn" id="rprt_clsn_yn" value="N" /><!-- 보고서마감여부 -->
				<input type="hidden" name="bndl_ddlg_yn" id="bndl_ddlg_yn" value="N" /><!-- 일괄실사여부 -->
			
				<div class="subTitle">
					<ul><li class="txt">실사기준일자 관리</li></ul>
				</div>
				<table class="tableWrap">
					<colgroup>
						<col width="15%" />
						<col width="35%" />
						<col width="15%" />
						<col width="*" />
					</colgroup>
					<tbody>
					  	<tr>
							<th class="center">보고조약구분<font color="red">*</font></th>
							<td>
								<fc:code upperCd="GD_M_DDLG.RPT_TRTY_DSCD" id="rpt_trty_dscd_nm" name="rpt_trty_dscd_nm" cssClass="AXSelect" style="width:100px;" firstOption="<option value=\"\">:: 선택 ::</option>" />													
							</td>
							<th class="center">보고년월<font color="red">*</font></th>
							<td>
								<input type="text" name="rpt_ym_nm" id="rpt_ym_nm" value="${dmap.rpt_ym_nm }" readonly="readonly" class="AXInput W100" />
							</td>
						</tr>
					  	<tr>
							<th class="center">잔액 기준일<font color="red">*</font></th>
							<td>
								<input type="text" name="rmnd_bs_dt" id="rmnd_bs_dt" value="${dmap.rmnd_bs_dt_nm }" class="AXInput W100" />
							</td>
							<th class="center">실사수행기간<font color="red">*</font></th>
							<td colspan="3">
								<input type="text" name="ddlg_st_dt" id="ddlg_st_dt" value="${dmap.ddlg_st_dt_nm }" class="AXInput W100" /> -
								<input type="text" name="ddlg_nd_dt" id="ddlg_nd_dt" value="${dmap.ddlg_nd_dt_nm }" class="AXInput W100" />
							</td>
						</tr>
					  	<tr>
							<th class="center">보고 완료일<font color="red">*</font></th>
							<td colspan="3">
								<input type="text" name="rpt_cplt_dt" id="rpt_cplt_dt" value="${dmap.rpt_cplt_dt_nm }" class="AXInput W100" />
							</td>
						</tr>
					  	<tr>
							<th class="center">기준환율<font color="red">*</font></th>
							<td colspan="3">
								<fc:code upperCd="748" id="crcd_nm" name="crcd_nm" cssClass="AXSelect" style="width:90%;" firstOption="<option value=\"\">:: 선택 ::</option>" />
								<input type="hidden" name="crcd" id="crcd" value="USD" class="AXInput W100"  />
								<div style="margin-top: 5px;">
									<input type="text" name="bs_exrt" id="bs_exrt" value="${dmap.bs_exrt_nm }" class="AXInput W100" maxlength="13" style="text-align:right;" /> 원		
								</div>
							</td>
						</tr>
					  	<%-- <tr>
							<th class="center">보고서생성마감여부<font color="red">*</font></th>
							<td colspan="3">
								<select id="rprt_clsn_yn_nm" name="rprt_clsn_yn_nm" class="AXSelect" style="width:100px;" disabled="disabled" >
									<option value="">:: 선택 ::</option>
									<option value="Y" ${dmap.rprt_clsn_yn eq 'Y' ? 'selected' : '' }>Y</option>
									<option value="N" ${dmap.rprt_clsn_yn eq 'N' ? 'selected' : '' }>N</option>
								</select>
							</td>
						</tr> --%>
					</tbody>
				</table>
				
				
				<div class="subTitle">
					<ul><li class="txt">기준금액관리</li></ul>
				</div>
				<table class="tableWrap">
					<colgroup>
						<col width="40%" />
						<col width="40%" />
						<col width="*" />
					</colgroup>
					<thead>
					  	<tr>
							<th class="center">기준금액분류</th>
							<th class="center">유형</th>
							<th class="center">금액<font color="red">*</font></th>
						</tr>
					</thead>
					<tbody>
						<c:if test="${!empty list }">
							<c:forEach var="item" items="${list }">
								
								<c:if test="${item.bs_amt_lclcd eq '01' and item.bs_amt_sclcd eq '01'}">
							  	<tr>
									<td rowspan="3">실사대상 기준금액</td>
									<td>소액계좌(개인고객)</td>
									<td style="text-align: right;">
										<input type="text" name="trty_bs_amt_0101" id="trty_bs_amt_0101" value="${item.trty_bs_amt_nm}" class="AXInput W100" maxlength="15" style="text-align:right;" />
									</td>
								</tr>
								</c:if>
								
								<c:if test="${item.bs_amt_lclcd eq '01' and item.bs_amt_sclcd eq '02'}">
							  	<tr>
									<td>고액계좌(개인고객)</td>
									<td style="text-align: right;">
										<input type="text" name="trty_bs_amt_0102" id="trty_bs_amt_0102" value="${item.trty_bs_amt_nm}" class="AXInput W100" maxlength="15" style="text-align:right;" />
									</td>
								</tr>
								</c:if>
								
								<c:if test="${item.bs_amt_lclcd eq '01' and item.bs_amt_sclcd eq '03'}">
							  	<tr>
									<td>대상기준금액(법인고객)</td>
									<td style="text-align: right;">
										<input type="text" name="trty_bs_amt_0103" id="trty_bs_amt_0103" value="${item.trty_bs_amt_nm}" class="AXInput W100" maxlength="15" style="text-align:right;" />
									</td>
								</tr>
								</c:if>
								
								<c:if test="${item.bs_amt_lclcd eq '02' and item.bs_amt_sclcd eq '01'}">
							  	<tr>
									<td rowspan="3">개인보고 제외 기준금액관리</td>
									<td>기존 예금계좌</td>
									<td style="text-align: right;">
										<input type="text" name="trty_bs_amt_0201" id="trty_bs_amt_0201" value="${item.trty_bs_amt_nm}" class="AXInput W100" maxlength="15" style="text-align:right;" />
									</td>
								</tr>
								</c:if>
								
								<c:if test="${item.bs_amt_lclcd eq '02' and item.bs_amt_sclcd eq '02'}">
							  	<tr>
									<td>신규 예금계좌</td>
									<td style="text-align: right;">
										<input type="text" name="trty_bs_amt_0202" id="trty_bs_amt_0202" value="${item.trty_bs_amt_nm}" class="AXInput W100" maxlength="15" style="text-align:right;" />
									</td>
								</tr>
								</c:if>
								
								<c:if test="${item.bs_amt_lclcd eq '02' and item.bs_amt_sclcd eq '03'}">
							  	<tr>
									<td>기존 연금계좌</td>
									<td style="text-align: right;">
										<input type="text" name="trty_bs_amt_0203" id="trty_bs_amt_0203" value="${item.trty_bs_amt_nm}" class="AXInput W100" maxlength="15" style="text-align:right;" />
									</td>
								</tr>
								</c:if>
								
							</c:forEach>
						</c:if>
					
					
					
					</tbody>
				</table>
				
				<div class="subTitle">
					<ul><li class="txt">보고기관 정보</li></ul>
				</div>
				<table class="tableWrap">
					<colgroup>
						<col width="15%" />
						<col width="35%" />
						<col width="15%" />
						<col width="*" />
					</colgroup>
					<tbody>
					  	<tr>
							<th class="center">ionsoft GIIN코드<font color="red">*</font></th>
							<td colspan="3">
								<input type="text" name="irs_giin_cd" id="irs_giin_cd" value="${dmap.irs_giin_cd }" class="AXInput W200" maxlength="40" />
							</td>
						</tr>
					  	<tr>
							<th class="center">국세청보고 XML 문서 버전<font color="red">*</font></th>
							<td>
								<input type="text" name="ver_no" id="ver_no" value="${dmap.ver_no }" class="AXInput W100" maxlength="5" />
							</td>
							<th class="center">담당자 전화번호<font color="red">*</font></th>
							<td>
								<input type="text" name="prch_tlnm" id="prch_tlnm" value="${dmap.prch_tlnm }" class="AXInput W200" maxlength="40" />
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