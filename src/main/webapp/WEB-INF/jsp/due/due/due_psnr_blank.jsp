<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>


	<!-- Page Script 영역 -->
	<script type="text/javascript">
		

		//전역에서 객체 정의
		var cntryDueList = [];	//조세목적상 거주지
	
		//JQuery Ready
		$(document).ready(function() {
			//console.log("JQuery Ready!");

			//입력항목 비활성화
			$("#maskArea  input").prop("disabled", true);
			$("#maskArea  checkbox").prop("disabled", true);
			$("#maskArea  radio").prop("disabled", true);
			$("#maskArea  select").prop("disabled", true);
			$("#maskArea  button").prop("disabled", true);
		});
		
	</script>

<div id="maskArea">
	<div class="dueContent" style="margin: 20px;">
		
		<!-- 단락간격 -->
		<div class="mt20" style="clear: both;"></div>
		
	
			

		<div class="subTitle">
			<ul><li class="txt">1. 고객 인적 사항</li></ul>
		</div>
		<table class="tableWrap">
			<colgroup>
				<col width="10%" /><col width="10%" /><col width="30%" /><col width="20%" /><col width="30%" />
			</colgroup>
			<tbody>
				<tr>
					<th style="text-align:center;" colspan="2">고객명</th>
					<td>
						<input type="text" name="custNm" id="custNm" value="" class="AXInput W300"/>
					</td>
					<th style="text-align:center;">국가코드</th>
					<td colspan="4">
						<input type="text" name="custCntryCd" id="custCntryCd" value="" class="AXInput W50" disabled/>&nbsp;
						<input type="text" name="custCntryCdNm" id="custCntryCdNm" value="" class="AXInput W100" readonly/>&nbsp;
					</td>																	
				</tr>
				<tr>
					<th style="text-align:center;" colspan="2">생년월일</th>
					<td>
						<div style="position:relative;" >
							<input type="text" name="birthDt" id="birthDt" value="" numberOnly="true" class="AXInput W100" maxlength="8" />
						</div>	
					</td>
					<th style="text-align:center;">전화번호</th>
					<td>
						국가번호 : <input type="text" name="telNo0" id="telNo0" value="" numberOnly="true" maxlength="3" class="AXInput W50" />
						<a href="#" onclick="return false;"><img src="/images/common/btn_search.gif"></a><br/><br/>
						<input type="text" name="telNo1" id="telNo1" value="" numberOnly="true" maxlength="3" class="AXInput W30" /> - 
						<input type="text" name="telNo2" id="telNo2" value="" numberOnly="true" maxlength="4" class="AXInput W50" /> - 
						<input type="text" name="telNo3" id="telNo3" value="" numberOnly="true" maxlength="4" class="AXInput W50" />
					</td>
				</tr>
				<tr>
					<th style="text-align:center;" rowspan="3">거주지</th>
					<th style="text-align:center;">우편번호</th>
					<td colspan="3">
						<input type="text" name="post" id="post" value="" numberOnly="true" class="AXInput W100" />
						<button type="button" class="AXButtonSmall Blue btnPostSearch" >검색</button>
						
						<input type="checkbox" name="forgeinYn" id="forgeinYn" value="Y">
						<font color="blue"><b>*해외거주지주소 여부</b></font> 
					</td>
				</tr>
				<tr>
					<th style="text-align:center;">주소</th>
					<td colspan="3">
						<input type="text" name="baseAddr" id="baseAddr" value="" class="AXInput" style="width:80%"/>
					</td>
				</tr>
				<tr>
					<th style="text-align:center;">상세주소</th>
					<td colspan="3">
						<input type="text" name="dtlAddr" id="dtlAddr" value="" class="AXInput" style="width:80%"/>
					</td>
				</tr>
			</tbody>
		</table>
		
		
		<div class="subTitle">
			<ul><li class="txt">2. 해외 거주자 여부 확인</li></ul>
		</div>
		<table class="tableWrap">
			<colgroup>
				<col width="5%" /><col width="5%" /><col width="10%" /><col width="15%" /><col width="15%" /><col width="15%" /><col width="35%" />
			</colgroup>
			<tbody>
				<tr>
					<th colspan="6">가. 다음중 해당란에 체크(√)해 주시기 바랍니다.(①과 ②는 중복 선택이 가능합니다.)</th>
					<th style="text-align:center;">
						선택(√)
					</th>
				</tr>
				<tr>
					<td colspan="6">①  미국 거주자에 해당하는 경우 해당유형을 선택해 주시기 바랍니다.</td>
					<td style="padding-left:10px;">
						<fc:checkbox upperCd="716" id="usLiveKnd0" name="usLiveKnd" cssClass="usLiveKnd" labelClass="labelNone" value="01" /><br/>
						<fc:checkbox upperCd="716" id="usLiveKnd1" name="usLiveKnd" cssClass="usLiveKnd" labelClass="labelNone" value="02" /><br/>
						<fc:checkbox upperCd="716" id="usLiveKnd2" name="usLiveKnd" cssClass="usLiveKnd" labelClass="labelNone" value="03" />							
					</td>
				</tr>
				<tr>
					<td colspan="6">②  한국,미국 이외에 국가(또는 지역)에 조세목적상 거주지가 있음</td>
					<td style="text-align:center;">
						<input type="checkbox" name="otherLiveYn" id="otherLiveYn" value="Y">							
					</td>
				</tr>
				<tr>
					<td colspan="6">③ ①, ② 모두 해당사항없음</td>
					<td style="text-align:center;">
						<input type="checkbox" name="notLiveYn" id="notLiveYn" value="Y"> 							
					</td>
				</tr>

				<tr>
					<th colspan="7">나. 가.에서 ①또는 ②에 표기한 경우 영문성명, 영문주소, 조세목적상 거주지 및 납세자번호(TIN: Taxpayer Identification Number)등을 작성해<br/> 주시기 바랍니다.</th>
				</tr>
			</tbody>
		</table>
		<div id="opt1" style="position:relative;">
			<table class="tableWrap">
				<colgroup>
					<col width="5%" /><col width="5%" /><col width="10%" /><col width="15%" /><col width="15%" /><col width="15%" /><col width="35%" />
				</colgroup>
				<tbody>
					<tr>
						<th colspan="2" style="text-align:center;border-top-style:hidden;">영문성명</th>
						<th style="text-align:center;border-top-style:hidden;">성(Sur<br/>Name)</th>
						<td colspan="2" style="border-top-style:hidden;">
 							<input type="text" name="custLsNm" id="custLsNm" value="" alphaOnly="true" class="AXInput W200" data-preserve="Y" />
						</td>
						<th style="text-align:center;border-top-style:hidden;">명(Given<br/>Name)</th>
						<td style="border-top-style:hidden;">
							<input type="text" name="custFsNm" id="custFsNm" value="" alphaOnly="true" class="AXInput W200" />
						</td>
					</tr>
					<tr>
						<th rowspan="3" colspan="2" style="text-align:center;">현재 거주지<br/>주소 (영문)</th>
						<th style="text-align:center;">국가코드</th>
						<td colspan="4">
							<input type="text" name="resCntryCd" id="resCntryCd" value="" class="AXInput W50" disabled/>&nbsp;
							<input type="text" name="resCntryNm" id="resCntryNm" value="" class="AXInput W100" />&nbsp;
							<a href="#" onclick="return false;"><img src="/images/common/btn_search.gif"></a>
						</td>
					</tr>
					<tr>
						<th style="text-align:center;">주소</th>
						<td colspan="4">
							<input type="text" name="resBaseAddr" id="resBaseAddr" value="" alphaOnly="true" class="AXInput" style="width:80%"/>
						</td>
					</tr>
					<tr>
						<th style="text-align:center;">상세주소</th>
						<td colspan="4">
							<input type="text" name="resDtlAddr" id="resDtlAddr" value="" alphaOnly="true" class="AXInput" style="width:80%" />
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="convertEng('resBaseAddr:resDtlAddr');return false;">영문변환</button>
						</td>
					</tr>
				</tbody>
			</table>
			<table class="tableWrap">
				<colgroup>
					<col width="5%" /><col width="5%" /><col width="10%" /><col width="15%" /><col width="15%" /><col width="15%" /><col width="35%" />
				</colgroup>
				<tbody>
					<tr>
						<th colspan="4" style="text-align:center;border-top-style:hidden;">조세목적상 거주지 국가명(영문)</th>
						<th colspan="2" style="text-align:center;border-top-style:hidden;">납세자번호(TIN: SSN 또는 ITIN)</th>
						<th style="text-align:center;border-top-style:hidden;">납세자번호 미제출 사유<br/>(미국은 미제출 불가)</th>
					</tr>
					<tr>
						<td style="text-align:center;"><b>1</b></td>
						<td colspan="3">
							<input type="text" name="cntryCd1" id="cntryCd1" value="" class="AXInput W50" data-index="1" disabled/>&nbsp;
							<input type="text" name="cntryCdNm1" id="cntryCdNm1" value="" class="AXInput W100" />&nbsp;
							<a href="#" onclick="return false;"><img src="/images/common/btn_search.gif"></a>
							<button type="button" class="AXButtonSmall Gray" onclick="removeCntryDue('1');">삭제</button>
						</td>
						<td colspan="2"  style="text-align:center;">
							<input type="text" name="tinNo" id="tinNo1" value="" class="AXInput W200" maxlength="30" />
						</td>
						<td style="text-align:center;">
							<fc:radio upperCd="717" id="unrptKnd1_0" name="unrptKnd1" cssClass="unselectableRadio" labelClass="labelNone" value="01" />
							<fc:radio upperCd="717" id="unrptKnd1_1" name="unrptKnd1" cssClass="unselectableRadio" labelClass="labelNone" value="02" />
							<fc:radio upperCd="717" id="unrptKnd1_2" name="unrptKnd1" cssClass="unselectableRadio" labelClass="labelNone" value="03" />
						</td>
					</tr>
					<tr>
						<td style="text-align:center;"><b>2</b></td>
						<td colspan="3">
							<input type="text" name="cntryCd2" id="cntryCd2" value="" class="AXInput W50" data-index="2" disabled/>&nbsp;
							<input type="text" name="cntryCdNm2" id="cntryCdNm2" value="" class="AXInput W100" />&nbsp;
							<a href="#" onclick="return false;"><img src="/images/common/btn_search.gif"></a>
							<button type="button" class="AXButtonSmall Gray" onclick="removeCntryDue('2');">삭제</button>
						</td>
						<td colspan="2"  style="text-align:center;">
							<input type="text" name="tinNo2" id="tinNo2" value="" class="AXInput W200" maxlength="30" />
						</td>
						<td style="text-align:center;">
							<fc:radio upperCd="717" id="unrptKnd2_0" name="unrptKnd2" cssClass="unselectableRadio" labelClass="labelNone" value="01" />
							<fc:radio upperCd="717" id="unrptKnd2_1" name="unrptKnd2" cssClass="unselectableRadio" labelClass="labelNone" value="02" />
							<fc:radio upperCd="717" id="unrptKnd2_2" name="unrptKnd2" cssClass="unselectableRadio" labelClass="labelNone" value="03" />
						</td>
					</tr>
					<tr>
						<td style="text-align:center;"><b>3</b></td>
						<td colspan="3">
							<input type="text" name="cntryCd3" id="cntryCd3" value="" class="AXInput W50" data-index="3" disabled/>&nbsp;
							<input type="text" name="cntryCdNm3" id="cntryCdNm3" value="" class="AXInput W100" />&nbsp;
							<a href="#" onclick="return false;"><img src="/images/common/btn_search.gif"></a>
							<button type="button" class="AXButtonSmall Gray" onclick="removeCntryDue('3');">삭제</button>
						</td>
						<td colspan="2"  style="text-align:center;">
							<input type="text" name="tinNo0" id="tinNo3" value="" class="AXInput W200" maxlength="30" />
						</td>
						<td style="text-align:center;">
							<fc:radio upperCd="717" id="unrptKnd3_0" name="unrptKnd3" cssClass="unselectableRadio" labelClass="labelNone" value="01" />
							<fc:radio upperCd="717" id="unrptKnd3_1" name="unrptKnd3" cssClass="unselectableRadio" labelClass="labelNone" value="02" />
							<fc:radio upperCd="717" id="unrptKnd3_2" name="unrptKnd3" cssClass="unselectableRadio" labelClass="labelNone" value="03" />
						</td>
					</tr>
					<tr>
						<td colspan="4" style="text-align:center;"><b>미제출 사유가 '미취득'인 경우<br/> 사유를 기재하여 주십시요.</b></td>
						<td colspan="3">
							<input type="text" name="unrptRsn" id="unrptRsn" value="" class="AXInput" style="width:80%" />
						</td>
					</tr>
				</tbody>
			</table>
		</div>
		
		
		
		<div class="subTitle">
			<ul><li class="txt">3. 대리인 정보</li></ul>
		</div>
		<table class="tableWrap">
			<colgroup>
				<col width="10%" /><col width="10%" /><col width="30%" /><col width="20%" /><col width="30%" />
			</colgroup>
			<tbody>
				<tr>
					<th style="text-align:center;" colspan="2">대리인명</th>
					<td>
						<input type="text" name="reprsntNm" id="reprsntNm" value="" class="AXInput W200" />
					</td>
					<th style="text-align:center;">대리인영문명</th>
					<td>
						<input type="text" name="reprsntEngNm" id="reprsntEngNm" value="" alphaOnly="true" class="AXInput W200" />
					</td>
				</tr>
				<tr>
					<th style="text-align:center;">영문성명</th>
					<th style="text-align:center;">성(Sur<br/>Name)</th>
					<td>
						<input type="text" name="reprsntLsNm" id="reprsntLsNm" value="" alphaOnly="true" class="AXInput W200" />
					</td>
					<th style="text-align:center;">명(Given<br/>Name)</th>
					<td>
						<input type="text" name="reprsntFsNm" id="reprsntFsNm" value="" alphaOnly="true" class="AXInput W200" />
					</td>
				</tr>
				
				<tr>
					<td colspan="5"><b>
					■ 본인은 본 확인서를 작성함에 있어 기재 내용에 오류 또는 허위가 없을을 확인하며, 기재 내용에 변경이 있을 경우 30일 이내에 귀사에 통지하겠습니다.<br/>
					■ 본인은 상황 변경이 있는 경우 본 확인서 작성 요청일로부터 90일 이내에 변경된 내용에 대한 본 확인서를 제출하겠습니다.<br/>
					■ 본인은 보고대상 금융계좌에 해당하는 경우 또는 본 서식에 요청된 정보가 제공되지 않을 경우 관련 법에 의해 개인정보 및 계좌(계약)관련 정보가 국세청<br/>
					에 보고되고 거주관할권 등에 제공될 수 있음을 충분히 설명듣고 이해하였습니다.</b>
					</td>
				</tr>
			</tbody>
		</table>
		<!-- //tableWrap -->
		<br/>
		<!-- /tableWrap -->
		<table class="tableWrap">
			<colgroup>
				<col width="100%" />
			</colgroup>
			<tbody>
				<tr>
					<td>
						<b>1. 고객 인적사항</b><br/>
						&nbsp;고객님의 성명, 생년월일, 거주지 주소, 전화번호를 기입해 주시기 바랍니다.<br/>
						<b>2. 해외 거주자 여부 확인</b><br/>
						&nbsp;(1) 가.에서 ①,②  중 하나에 표기한 고객님꼐서는 나.의 <b><u>영문 성명, 현재 거주지 주소(영문), 조세목적상 거주지 국가명</u></b>과 <b><u>납세자번호</u></b>를 작성해 주시기 바랍니다.<br/>
						&nbsp;(2) 납세자번호를 제출하지 못할 경우에는 미제출 사유를 선택하시기 바라며, 미제출 사유가 '미취득'인 경우에는 그 사유를 작성해 주시기 바랍니다.<br/>
						&nbsp;<b>단, 조세목적상 거주지가 미국인 경우에는 반드시 납세자번호(SSN(Social Security Number) 또는 ITIN(Individual Tax Identification Number))를 작성하셔야 합니다.</b><br/>
						<b>3. 본인 확인</b><br/>
						&nbsp;반드시 본인이 작성일 및 성명을 기재후 서명 또는 인감을 날인해 주시기 바랍니다.
					</td>
				</tr>
			</tbody>
		</table>

	
		<div class="mt40" style="clear: both;"></div>
	</div>
</div>