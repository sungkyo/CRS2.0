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
		
		<!-- /subTitle -->
			<div>
				<ul><li class="txt"><b>▶본 확인서는 상호주의에 따른 정기적인 금융정보의 교환을 위한 조세조약의 이행과 관련하여 
				「국제조세조정에 관한 법률」 제 31조 및 같은 법 시행령 제 47조에 의거한 「정기 금융정보 자동교환을 위한 조세조약 이행규정」에 의하여 작성이 요구되는 필수서식입니다.</b></li></ul>
			</div>
			

		<!-- /subTitle -->
			<div class="subTitle">
				<ul><li class="txt">가. 고객 정보</li></ul>
			</div>
			<!-- //subTitle -->				
			<!-- /tableWrap -->
			<table class="tableWrap">
				<colgroup>
					<col width="10%" /><col width="10%" /><col width="30%" /><col width="20%" /><col width="30%" />
				</colgroup>
				<tbody>	
					<tr>
						<th style="text-align:center;" colspan="2" rowspan="2">법인명</th>
						<td>(한글)
							<input type="text" name="custNm" id="custNm" value="" class="AXInput W140" />						
						</td>		
						<th style="text-align:center;" rowspan="2">전화번호</th>
						<td rowspan="2">
							국가번호 : <input type="text" name="telNo0" id="telNo0" value="" numberOnly="true" maxlength="3" class="AXInput W50" />
							<a href="javascript:popupSearchNationNum('0')"><img src="/images/common/btn_search.gif"></a>
							<br/><br/><input type="text" name="telNo1" id="telNo1" value="" numberOnly="true" maxlength="3" class="AXInput W30" /> - <input type="text" name="telNo2" id="telNo2" value="" numberOnly="true"  maxlength="4" class="AXInput W50" /> - <input type="text" name="telNo3" id="telNo3" value="" numberOnly="true"  maxlength="4" class="AXInput W50" />
						</td>									
					</tr>
					
					<tr>
						<td>(영문)
						<input type="text" name="custEngNm" id="custEngNm" value="" class="AXInput W140" />
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="convertEng('custEngNm:');return false;">영문변환</button>	
						</td>
					</tr>
					
					<tr>
						<th style="text-align:center;" colspan="2" >법인등록번호</th>
						<td>
							<input type="text" name="cprNo1" id="cprNo1" value="" numberOnly="true" maxlength="6" class="AXInput W80" /> - <input type="text" name="cprNo2" id="cprNo2" value="" numberOnly="true" maxlength="7" class="AXInput W80" />
						</td>			
						<th style="text-align:center;">사업자등록번호</th>
						<td>							
							<input type="text" name="rnmNo1" id="rnmNo1" value="" numberOnly="true" maxlength="3" class="AXInput W50" /> - <input type="text" name="rnmNo2" id="rnmNo2" value="" numberOnly="true" maxlength="2" class="AXInput W50" /> - <input type="text" name="rnmNo3" id="rnmNo3" value="" numberOnly="true" maxlength="5" class="AXInput W50" />							 					
						</td>		
					</tr>
					
					<tr>
						<th style="text-align:center;" rowspan="3">거주지 주소<br/>(본사 주소)</th>
						<th style="text-align:center;">국가코드</th>						
						<td colspan="3">							
							<input type="text" name="cntryCd0" id="cntryCd0" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="cntryCdNm0" id="cntryCdNm0" value="" class="AXInput W150" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('0')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" >삭제</button>&nbsp;
							※한국이 아닌 경우 주소를 영어로 작성해 주시기 바랍니다.			
						</td>			
					</tr>
					<tr>						
						<th style="text-align:center;">주소</th>						
						<td colspan="3">
							<input type="text" name="baseAddr" id="baseAddr" value="" alphaOnly="true" class="AXInput" style="width:80%"/>						
						</td>			
					</tr>
					<tr>						
						<th style="text-align:center;">상세주소</th>						
						<td colspan="3">
							<input type="text" name="dtlAddr" id="dtlAddr" value="" class="AXInput" style="width:80%"/>
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="convertEng('baseAddr:dtlAddr');return false;">영문변환</button>								
						</td>			
					</tr>					
				</tbody>
			</table>
			
			<!-- /subTitle -->
			<div class="subTitle">
				<ul><li class="txt">나. 조세목적상 거주지국 확인(한국인 경우 기재 생략)</li></ul>
			</div>
			
			
			<table class="tableWrap">
				<tbody>					
					<tr>
						<th colspan="4" style="text-align:center;border-top-style:hidden;">본사 설립지국 등(조세목적상 거주지국)</th>					
						<th style="text-align:center;border-top-style:hidden;">납세자번호(TIN)</th>
						<th colspan="2" style="text-align:center;border-top-style:hidden;">납세자번호 미기재 사유 선택(√)</th>		
						
						<!-- <br/>(미국은 미제출 불가) -->		
					</tr>
					<tr>
						<td style="text-align:center;"><b>1</b></td>					
						<td colspan="3">
							<input type="text" name="taxCntryCd01" id="taxCntryCd01" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="taxCntryCdNm01" id="taxCntryCdNm01" value="" class="AXInput W100" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('01')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" >삭제</button>		
						</td>
						<td style="text-align:center;">
							<input type="text" name="tinNo01" id="tinNo01" value="" numberAlpha="true" class="AXInput W200"  maxlength="30" />						
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="radio" id="unrptKnd011" name="unrptKnd01" class="unselectableRadio" style="" value="01"   /><label for="unrptKnd011" class="labelNone">미발급 국가</label>&nbsp;
							<input type="radio" id="unrptKnd012" name="unrptKnd01" class="unselectableRadio" style="" value="02"   /><label for="unrptKnd012" class="labelNone">조세당국이 요구하지 않음</label>&nbsp;
							<input type="radio" id="unrptKnd013" name="unrptKnd01" class="unselectableRadio" style="" value="03"   /><label for="unrptKnd013" class="labelNone">미취득</label>							
						</td>							
					</tr>
					<tr>
						<td style="text-align:center;"><b>2</b></td>					
						<td colspan="3">
							<input type="text" name="taxCntryCd02" id="taxCntryCd02" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="taxCntryCdNm02" id="taxCntryCdNm02" value="" class="AXInput W100" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('02')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" >삭제</button>						
						</td>
						<td style="text-align:center;">
							<input type="text" name="tinNo02" id="tinNo02" value="" numberAlpha="true" class="AXInput W200" maxlength="30" />						
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="radio" id="unrptKnd021" name="unrptKnd02" class="unselectableRadio" style="" value="01"   /><label for="unrptKnd021" class="labelNone">미발급 국가</label>&nbsp;
							<input type="radio" id="unrptKnd022" name="unrptKnd02" class="unselectableRadio" style="" value="02"   /><label for="unrptKnd022" class="labelNone">조세당국이 요구하지 않음</label>&nbsp;
							<input type="radio" id="unrptKnd023" name="unrptKnd02" class="unselectableRadio" style="" value="03"   /><label for="unrptKnd023" class="labelNone">미취득</label>									
						</td>						
					</tr>
					<tr>
						<td style="text-align:center;"><b>3</b></td>					
						<td colspan="3">
							<input type="text" name="taxCntryCd03" id="taxCntryCd03" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="taxCntryCdNm03" id="taxCntryCdNm03" value="" class="AXInput W100" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('03')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" >삭제</button>						
						</td>
						<td style="text-align:center;">
							<input type="text" name="tinNo03" id="tinNo03" value="" numberAlpha="true" class="AXInput W200" maxlength="30" />						
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="radio" id="unrptKnd031" name="unrptKnd03" class="unselectableRadio" style="" value="01"   /><label for="unrptKnd031" class="labelNone">미발급 국가</label>&nbsp;
							<input type="radio" id="unrptKnd032" name="unrptKnd03" class="unselectableRadio" style="" value="02"   /><label for="unrptKnd032" class="labelNone">조세당국이 요구하지 않음</label>&nbsp;
							<input type="radio" id="unrptKnd033" name="unrptKnd03" class="unselectableRadio" style="" value="03"   /><label for="unrptKnd033" class="labelNone">미취득</label>							
						</td>						
					</tr>
					<tr>
						<td colspan="4" style="text-align:center;"><b>미기재 사유가 '미취득'인 경우<br/> 사유를 기재하여 주십시오</b></td>					
						<td colspan="3">
							<input type="text" name="unrptRsn0" id="unrptRsn0" value="" class="AXInput" style="width:550px"/>						
						</td>											
					</tr>
				</tbody>
			</table>	


			<div class="subTitle">
				<ul><li class="txt">다. 확인사항</li></ul>
			</div>


			<table class="tableWrap">
				<colgroup>
					<col width="5%" /><col width="75%" /><col width="20%" />
				</colgroup>
				<tbody>		
					<tr>
						<th colspan="3">■ 아래 질문 ①~④ 질문에 순차적으로 답변해 주시기 바랍니다.<br/>
						■ 용어 설명 및 상세한 작성방법은 [본인확인서(법인용)설명서]를 참조하시기 바랍니다.
						</th>														
					</tr>																		
					<tr>
						<td style="text-align:center;">① </td>
						<td>귀 법인은 <b>조세목적상 미국법인 또는 미국기관</b> 등에 해당하십니까?<br/>[예]를 선택한 경우 뒷면 ⑤항을 작성하시고, 아래 ②항으로 이동<br/>[아니오]를 선택한 경우, 아래 ②항으로 이동 </td>
						<td style="text-align:center;">							
							<input type="radio" name="resUsYn" id="resUsYn1" value="Y" >예&nbsp;&nbsp;						
							<input type="radio" name="resUsYn" id="resUsYn2" value="N" >아니요												
						</td>							
					</tr>
					<tr>
						<td style="text-align:center;">② </td>
						<td>귀 법인은 <b>예금기관, 수탁기관, 투자법인 또는 특정보험회사(이하 "금융회사")</b>에 해당하십니까?<br/>[예]를 선택한 경우 아래 항목은 답변하실 필요 없이 뒷면 ⑥항 및 「라.본인확인」작성 후 완료<br/>[아니오]를 선택한 경우 질문 ③항으로 이동</td>
						<td style="text-align:center;">
							<input type="radio" name="coFinYn" id="coFinYn1" value="Y" >예&nbsp;&nbsp;						
							<input type="radio" name="coFinYn" id="coFinYn2" value="N" >아니요							
						</td>							
					</tr>
				
					<tr>
						<td rowspan="2" style="text-align:center;">③</td>
						<td>귀 법인은 다음의 <b>능동적 비금융법인</b> 중 하나에 해당하십니까?<br/>[예]를 선택한 경우 다음 중 해당하는 유형에 체크(√)하고「라.본인확인」작성 후 완료, [아니오]를 선택한 경우 아래 ④항으로 이동</td>
						<td style="text-align:center;">
							<input type="radio" name="atvUnfinYn" id="atvUnfinYn1" value="Y" class="na-3-1">예&nbsp;&nbsp;						
							<input type="radio" name="atvUnfinYn" id="atvUnfinYn2" value="N" class="na-3-1">아니요							
						</td>							
					</tr>	
					<tr>						
						<td colspan="2">
							<table class="tableWrap" width="100%">
								<colgroup>
									<col width="40%" /><col width="60%" />
								</colgroup>
								<tbody>	
									<tr>						
										<td colspan="4" style="border-style:hidden;">
											<input type="radio" id="atvUnfinKnd2" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="02"/><label for="atvUnfinKnd1" class="labelNone">01.능동적 일반법인</label>: 직전 연도 총 수입의 50% 미만이 수동적 수입이고, 직전 연도의 보유 자산 중 50%미만이 수동적 수입을 창출하거나 수동적 수입의 창출을 위하여 보유된 경우  						 
										</td>	
									</tr>
									<tr>
										<td style="border-style:hidden;">	
											<input type="radio" id="atvUnfinKnd9" name="atvUnfinKnd" class="unselectableRadio na-3" style="" value="09"/><label for="atvUnfinKnd1" class="labelNone">02.주권상장법인</label>			 													
										</td>		
										<td style="border-style:hidden;">				 									
				 							<input type="radio" id="atvUnfinKnd1" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="01"/><label for="atvUnfinKnd1" class="labelNone">08.신생 비금융외국법인</label>		 
										</td>	
									</tr>
									<tr>
										<td style="border-style:hidden;">
											<input type="radio" id="atvUnfinKnd10" name="atvUnfinKnd" class="unselectableRadio na-3" style="" value="10"/><label for="atvUnfinKnd10" class="labelNone">03.주권상장법인의 특수관계법인</label>
										</td>
										<td style="border-style:hidden;">	
											<input type="radio" id="atvUnfinKnd3" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="03"/><label for="atvUnfinKnd3" class="labelNone">09.청산 또는 조직 변경 중인 비금융 법인</label>			 							
										</td>	
									</tr>
									<tr>										
										<td style="border-style:hidden;">				 									
				 							<input type="radio" id="atvUnfinKnd7" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="07"/><label for="atvUnfinKnd7" class="labelNone">04.미국령 소재 법인</label>			 
										</td>			
										<td style="border-style:hidden;">		
											<input type="radio" id="atvUnfinKnd6" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="06"/><label for="atvUnfinKnd6" class="labelNone">10.비금융그룹</label>			 							
										</td>										
									</tr>
									<tr>										
										<td style="border-style:hidden;">	
											<input type="radio" id="atvUnfinKnd5" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="05"/><label for="atvUnfinKnd5" class="labelNone">05.지주회사/재무센터/전속금융회사</label>						 			 							
										</td>							
										<td style="border-style:hidden;">				 							
				 							<input type="radio" id="atvUnfinKnd8" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="08"/><label for="atvUnfinKnd8" class="labelNone">11.미국연방세법 제501(C)법인</label>						 
										</td>					
									</tr>
									<tr>
										<td style="border-style:hidden;">
											<input type="radio" id="atvUnfinKnd11" name="atvUnfinKnd" class="unselectableRadio na-3" style="" value="11"/><label for="atvUnfinKnd11" class="labelNone">06.정부기관(정부소유 법인 포함)</label>
										</td>
										<td style="border-style:hidden;">
											<input type="radio" id="atvUnfinKnd12" name="atvUnfinKnd" class="unselectableRadio na-3" style="" value="12"/><label for="atvUnfinKnd12" class="labelNone">12.중앙은행</label>
										</td>
									</tr>
									<tr>
										<td style="border-style:hidden;">
											<input type="radio" id="atvUnfinKnd13" name="atvUnfinKnd" class="unselectableRadio na-3" style="" value="13"/><label for="atvUnfinKnd13" class="labelNone">07.국제기구</label>
										</td>												
										<td style="border-style:hidden;">	
											<input type="radio" id="atvUnfinKnd4" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="04"/><label for="atvUnfinKnd4" class="labelNone">13.공익적 법인</label>			 								
										</td>		
									</tr>				
									<tr>
										<td colspan ="4" style="border-style:hidden;">
											<table class="tableWrap" width="90%">
												<colgroup>
													<col width="100%" />
												</colgroup>
												<tbody>						
													<tr>	
														<td>▶ 수동적 수입이란 이자, 배당, 임대료, 수동적 자산 매각이익 등에서 발생한 수입을 의미하며, 적극적인 영업활동에 의한 임대료는 제외한다.</td>
													</tr>
												</tbody>
											</table>		  						 
										</td>			
									</tr>
								</tbody>
							</table>								
						</td>							
					</tr>
					<tr>
						<td rowspan="2" style="text-align:center;">④</td>
						<td>②~③ 질문에 모두 [아니오]로 답변하신 귀 법인은 <b>수동적 비금융법인</b>에 해당합니다.<br/>귀 법인에 실질적인 지배력(25%초과 지분 직·간접적 보유 포함)을 행사하는 해외 납세자가 있으십니까?<br/>
							[예]를 선택한 경우, 뒷면 ⑦항 및 「라.본인확인」작성 후 완료<br/>[아니오]를 선택한 경우, 「라.본인확인」작성 후 완료
						</td>
						<td style="text-align:center;">
							<input type="radio" name="psvUnfinYn" id="psvUnfinYn1" value="Y" class="na-4-1">예&nbsp;&nbsp;						
							<input type="radio" name="psvUnfinYn" id="psvUnfinYn2" value="N" class="na-4-1">아니요							
						</td>							
					</tr>	
					<tr>						
						<td colspan="2"><b>▶ "수동적 비금융법인"</b>이란 직전 연도 <b>총 수입의 50% 이상이 수동적 수입</b>에 해당하고, 직전 연도의 보유 자산 중 50% 이상이 수동적 수입을<br/>창출하거나 수동적 수입의 창출을 위하여 보유되는 법인을 의미합니다.
						</td>
					</tr>	
				</tbody>
			</table>	
				
			<table class="tableWrap">
				<colgroup>
					<col width="100%" />
				</colgroup>
				
				
				<tbody>	
					<tr>
						<th style="text-align:center;">추가 확인 사항</th>
					</tr>	 
					<tr>
						<td>본 페이지에서는 본인확인서(법인용) 앞면의 다. 확인사항에 귀 법인이 기재하신 내용 중 [예]라고 표기한 사항에 대하여 추가로 확인하고자 합니다.<br/>
							해당 항목에 대한 답변을 기재한 후 앞면의 라.본인 확인란을 작성하셔서 당사에 제출해 주시기 바랍니다.
						</td>
					</tr>
				</tbody>
			</table>	


			<div class="subTitle">
				<ul><li class="txt">A. FATCA 보고제외(다-① 질문에 [예]를 선택한 경우)</li></ul>
			</div>


			<table class="tableWrap">
				<colgroup>
					<col width="5%" /><col width="70%" /><col width="25%" />
				</colgroup>
				<tbody>							
					<tr>
						<td rowspan="2" style="text-align:center;">⑤</td>
						<td><b>미국법인 또는 미국기관 등에 해당하는 경우</b> - 다음의 보고 제외 미국법인 유형중 해당하십니까?<br/>[예]를 선택한 경우 다음 중 해당하는 유형에 체크(√)하시기 바랍니다.</td>
						<td style="text-align:center;">
							<input type="radio" name="rptUnsubYn" id="rptUnsubYn1" value="Y" class="na-1">예&nbsp;&nbsp;						
							<input type="radio" name="rptUnsubYn" id="rptUnsubYn2" value="N" class="na-1">아니요							
						</td>							
					</tr>	
					<tr>						
						<td colspan="2">
							<table class="tableWrap" width="100%">
								<colgroup>
									<col width="30%" /><col width="40%" /><col width="30%" />
								</colgroup>
								<tbody>						
									<tr>										
										<td style="border-style:hidden;">				 
											<input type="radio" id="rptUnsubKnd1" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="01"/><label for="rptUnsubKnd1" class="labelNone">01.주권상장법인</label>									
										</td>	
										<td style="border-style:hidden;">				 
											<input type="radio" id="rptUnsubKnd2" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="02"/><label for="rptUnsubKnd2" class="labelNone">05.미국 세법에 따른 면세기구 또는 퇴직연금</label>									
										</td>	
										<td style="border-style:hidden;">				 							
				 							<input type="radio" id="rptUnsubKnd3" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="03"/><label for="rptUnsubKnd3" class="labelNone">09.미국 소재 공통투자신탁펀드</label>					 
										</td>			
									</tr>									
									<tr>										
										<td style="border-style:hidden;">		
											<input type="radio" id="rptUnsubKnd4" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="04"/><label for="rptUnsubKnd4" class="labelNone">02.주권상장법인의 특수관계법인</label>		 								
										</td>	
										<td style="border-style:hidden;">	
											<input type="radio" id="rptUnsubKnd5" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="05"/><label for="rptUnsubKnd5" class="labelNone">06.미국 소재 은행</label>	
										</td>	
										<td style="border-style:hidden;">				 							
											<input type="radio" id="rptUnsubKnd6" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="06"/><label for="rptUnsubKnd6" class="labelNone">10.미국 소재 특정 면세 신탁 등</label>
										</td>			
									</tr>
									<tr>										
										<td style="border-style:hidden;">				 						
											<input type="radio" id="rptUnsubKnd7" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="07"/><label for="rptUnsubKnd7" class="labelNone">03.미국 정부기관 등</label>	
										</td>	
										<td style="border-style:hidden;">				 							
											<input type="radio" id="rptUnsubKnd8" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="08"/><label for="rptUnsubKnd8" class="labelNone">07.미국 세법에 따른 부동산 투자신탁</label>
										</td>	
										<td style="border-style:hidden;">				 							
											<input type="radio" id="rptUnsubKnd9" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="09"/><label for="rptUnsubKnd9" class="labelNone">11.미국 소재 특정 금융상품 딜러</label>
										</td>			
									</tr>
									<tr>										
										<td style="border-style:hidden;">				 							
											<input type="radio" id="rptUnsubKnd10" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="10"/><label for="rptUnsubKnd10" class="labelNone">04.미국령 지역 관할정부(기관) 등</label>
										</td>	
										<td style="border-style:hidden;">
											<input type="radio" id="rptUnsubKnd11" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="11"/><label for="rptUnsubKnd11" class="labelNone">08.미국 소재 특정 규제 대상 투자회사 등</label>
										</td>	
										<td style="border-style:hidden;">
											<input type="radio" id="rptUnsubKnd12" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="12"/><label for="rptUnsubKnd12" class="labelNone">12.미국 소재 특정 중개인</label>
										</td>			
									</tr>
								</tbody>
							</table>								
						</td>							
					</tr>					
				</tbody>
			</table>


			<div class="subTitle">
				<ul><li class="txt">B. 금융회사(다-② 질문에 [예]를 선택한 경우)</li></ul>
			</div>


			<table class="tableWrap">
				<colgroup>
					<col width="5%" /><col width="5%" /><col width="15%" /><col width="50%" /><col width="25%" />
				</colgroup>
				<tbody>								
					<tr>
						<td rowspan="14" style="text-align:center;">⑥</td>
						<td colspan="4">금융회사에 해당하면 a,b,c,d(e,f) 항목 모두 작성해 주시기 바랍니다.<br/>▶ 금융지주회사 및 여신전문 금융회사(신용카드회사, 캐피탈 등)는 금융회사로 분류하지 않습니다.</td>
					</tr>	
					<tr>
						<td style="text-align:center;">a</td>
						<td colspan="2">CRS 협력관할권이 아닌 국가 또는 지역에 소재하며, 다른 금융회사가 지분을 수요하는 투자법인으로 실질지배자가 있습니까? [예]를 선택한 경우 ⑦항을 작성하시기 바랍니다.</td>
						<td style="text-align:center;">
							<input type="radio" name="rlRlrYn" id="rlRlrYn1" value="Y" onClick="checkNa5();" class="na-2">예&nbsp;&nbsp;						
							<input type="radio" name="rlRlrYn" id="rlRlrYn2" value="N" onClick="checkNa5();" class="na-2">아니요							
						</td>								
					</tr>	
					<tr>
						<td style="text-align:center;">b</td>
						<td colspan="2">국내 금융회사 또는 FATCA협정 체결국 금융회사입니까?</td>
						<td style="text-align:center;">
							<input type="radio" name="intnFtcYn" id="intnFtcYn1" value="Y" class="na-2">예&nbsp;&nbsp;						
							<input type="radio" name="intnFtcYn" id="intnFtcYn2" value="N" class="na-2">아니요							
						</td>								
					</tr>	
					<tr>
						<td style="text-align:center;">c</td>
						<td colspan="2">FATCA에 참여하지 않거나 미국국세청(IRS)으로부터 비참여 금융회사로 분류되어 있습니까?</td>
						<td style="text-align:center;">
							<input type="radio" name="irsRgsYn" id="irsRgsYn1" value="Y" class="na-2">예&nbsp;&nbsp;						
							<input type="radio" name="irsRgsYn" id="irsRgsYn2" value="N" class="na-2">아니요							
						</td>								
					</tr>			
					<tr>
						<td rowspan="2"style="text-align:center;">d</td>
						<td colspan="3">미국국세청(IRS)에 글로벌금융회사등록번호(GIIN)가 등록되어 있으면 d항목을 작성하고, 그렇지 않으면 e항목과 f항목을 작성해 주시기 바랍니다.</td>														
					</tr>
					<tr>
						<td colspan="3">
							<table class="tableWrap" width="100%">
								<colgroup>
									<col width="20%" /><col width="80%" />								
								</colgroup>
								<tbody>						
									<tr>										
										<td style="text-align:center;">
				 							GIIN						 
										</td>	
										<td style="text-align:center;">
				 							<input type="text" name="irsGiinNo1" id="irsGiinNo1" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo2" id="irsGiinNo2" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo3" id="irsGiinNo3" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo4" id="irsGiinNo4" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo5" id="irsGiinNo5" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo6" id="irsGiinNo6" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							· 
				 							<input type="text" name="irsGiinNo7" id="irsGiinNo7" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo8" id="irsGiinNo8" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo9" id="irsGiinNo9" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo10" id="irsGiinNo10" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo11" id="irsGiinNo11" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />
				 							·							 
				 							<input type="text" name="irsGiinNo12" id="irsGiinNo12" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 														 														 										             
				 							<input type="text" name="irsGiinNo13" id="irsGiinNo13" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							·
				 							<input type="text" name="irsGiinNo14" id="irsGiinNo14" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 														 														 										             
				 							<input type="text" name="irsGiinNo15" id="irsGiinNo15" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo16" id="irsGiinNo16" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 				 							
										</td>										
									</tr>																										
								</tbody>
							</table>
						</td>
					</tr>	
					<tr>
						<td rowspan="2" style="text-align:center;">e</td>
						<td colspan="2">글로벌금융회사등록번호(GIIN)가 없는 경우, 다음 중 해당하는 금융회사 유형이 있습니까?<br/>[예]를 선택한 경우 다음 중 해당하는 유형에 체크(√)하시기 바랍니다.<b>[FATCA비보고 대상유형 선택]</b></td>
						<td style="text-align:center;">
							<input type="radio" name="fatcaIrsUnrptYn" id="fatcaIrsUnrptYn1" value="Y" class="na-2" onClick="checkNa71();">예&nbsp;&nbsp;						
							<input type="radio" name="fatcaIrsUnrptYn" id="fatcaIrsUnrptYn2" value="N" class="na-2" onClick="checkNa71();">아니요							
						</td>								
					</tr>		
					<tr>						
							<td colspan="3">
								<table class="tableWrap" width="100%">
									<colgroup>
										<col width="30%" /><col width="40%" /><col width="30%" />
									</colgroup>
								<tbody>						
					<tr>					
							<td style="border-style:hidden;">		
								<input type="radio" id="fatcaIrsUnrptCd1" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="01"/><label for="fatcaIrsUnrptCd1" class="labelNone">01.지역고객 기반 금융회사</label>		 								
							</td>	
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd2" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="06"/><label for="fatcaIrsUnrptCd2" class="labelNone">07.피지배 외국회사</label>
							</td>
							<td style="border-style:hidden;">	
								<input type="radio" id="fatcaIrsUnrptCd3" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="11"/><label for="fatcaIrsUnrptCd3" class="labelNone">12.적격 퇴직연기금</label>	
							</td>																							
					</tr>									
					<tr>										
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd4" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="02"/><label for="fatcaIrsUnrptCd4" class="labelNone">02.지역은행</label>			
							</td>	
							<td style="border-style:hidden;">	
								<input type="radio" id="fatcaIrsUnrptCd5" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="07"/><label for="fatcaIrsUnrptCd5" class="labelNone">08.피후원 폐쇄형 투자기구</label>
							</td>						
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd6" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="12"/><label for="fatcaIrsUnrptCd6" class="labelNone">13.다수참여 퇴직펀드</label>				 							
							</td>
					</tr>									
					<tr>										
							<td style="border-style:hidden;">			
								<input type="radio" id="fatcaIrsUnrptCd7" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="03"/><label for="fatcaIrsUnrptCd7" class="labelNone">03.소액계좌 금융회사</label>	 							
							</td>	
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd8" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="08"/><label for="fatcaIrsUnrptCd8" class="labelNone">09.금융회사 자료제출형 투자법인</label>				 											
							</td>				
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd9" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="13"/><label for="fatcaIrsUnrptCd9" class="labelNone">14.소수참여 퇴직펀드</label>
							</td>	
					</tr>
					<tr>	
							<td style="border-style:hidden;">			
								<input type="radio" id="fatcaIrsUnrptCd10" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="04"/><label for="fatcaIrsUnrptCd10" class="labelNone">04.수탁자 자료제출형 신탁</label>	 												
							</td>		
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd11" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="09"/><label for="fatcaIrsUnrptCd11" class="labelNone">10.국내설립 면제집합투자기구</label>
							</td>					
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd12" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="14"/><label for="fatcaIrsUnrptCd12" class="labelNone">15.정부단체 등의 연금펀드</label>
							</td>		
					</tr>
					<tr>
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd13" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="05"/><label for="fatcaIrsUnrptCd13" class="labelNone">05.피후원 투자기구</label>
							</td>		
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd14" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="10"/><label for="fatcaIrsUnrptCd14" class="labelNone">11.한시적 채권발행 투자기구</label>
							</td>
							<td style="border-style:hidden;">	
								<input type="radio" id="fatcaIrsUnrptCd15" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="15"/><label for="fatcaIrsUnrptCd15" class="labelNone">16.특정 투자법인</label>			 							
							</td>				
					</tr>									
					<tr>											
							<td style="border-style:hidden;">	
								<input type="radio" id="fatcaIrsUnrptCd16" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="16"/><label for="fatcaIrsUnrptCd16" class="labelNone">06.별정우체국 연금관리단</label>				 							
							</td>	
					</tr>				 				
					</tbody>
					</table>							
					</td>								
					</tr>				
					<tr>
						<td rowspan="3" style="text-align:center;">f</td>						
						<td colspan="2">글로벌금융회사등록번호(GIIN)가 없는 경우, 다음 중 해당하는 금융회사 유형이 있습니까?<br/>[예]를 선택한 경우 다음 중 해당하는 유형에 체크(√)하시기 바랍니다.<b>[CRS비보고 대상유형 선택]</b></td>
						<td style="text-align:center;">
							<input type="radio" name="crsIrsUnrptYn" id="crsIrsUnrptYn1" value="Y" class="na-7-2" onClick="checkNa72();">예&nbsp;&nbsp;						
							<input type="radio" name="crsIrsUnrptYn" id="crsIrsUnrptYn2" value="N" class="na-7-2" onClick="checkNa72();">아니요							
						</td>											
					</tr>
					<tr>
					<td colspan="3">
							<table class="tableWrap" width="100%">
								<colgroup>
									<col width="30%" /><col width="40%" /><col width="30%" />
								</colgroup>
								<tbody>		
									<tr>										
										<td style="border-style:hidden;">	
											<input type="radio" id="crsIrsUnrptCd1" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="01"/><label for="crsIrsUnrptCd1" class="labelNone">17.국내지점전용 금융회사</label>			
										</td>
										<td style="border-style:hidden;">	
											<input type="radio" id="crsIrsUnrptCd2" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="04"/><label for="crsIrsUnrptCd2" class="labelNone">20.금융회사 자료제출형 투자법인</label>		
										</td>	
										<td style="border-style:hidden;">
											<input type="radio" id="crsIrsUnrptCd3" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="07"/><label for="crsIrsUnrptCd3" class="labelNone">23.소수참여 퇴직펀드</label>						
										</td>																									
									</tr>		
									<tr>	
										<td style="border-style:hidden;">
											<input type="radio" id="crsIrsUnrptCd4" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="02"/><label for="crsIrsUnrptCd4" class="labelNone">18.금융위원회 인정 금융회사</label>			
										</td>	
										<td style="border-style:hidden;">
											<input type="radio" id="crsIrsUnrptCd5" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="05"/><label for="crsIrsUnrptCd5" class="labelNone">21.면제집합투자기구</label>	
										</td>	
										<td style="border-style:hidden;">
											<input type="radio" id="crsIrsUnrptCd6" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="08"/><label for="crsIrsUnrptCd6" class="labelNone">24.정부단체 등의 연금펀드</label>			
										</td>																										
									</tr>									
									<tr>										
										<td style="border-style:hidden;">			
											<input type="radio" id="crsIrsUnrptCd7" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="03"/><label for="crsIrsUnrptCd7" class="labelNone">19.수탁자 자료 제출형 신탁</label>	
										</td>											
										<td style="border-style:hidden;">		
											<input type="radio" id="crsIrsUnrptCd8" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="06"/><label for="crsIrsUnrptCd8" class="labelNone">22.다수참여 퇴직펀드</label>		 							
										</td>	
										<td style="border-style:hidden;">	
											<input type="radio" id="crsIrsUnrptCd9" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="09"/><label for="crsIrsUnrptCd9" class="labelNone">25.별정우체국 연금관리단</label>			 							
										</td>
									</tr>									
								</tbody>
							</table>							
						</td>
					</tr>	
				</tbody>
			</table>

			<div class="subTitle">
				<ul><li class="txt">C. 실질적 지배자(다-④ 질문에 [예]를 선택한 경우 또는 B-⑥-a 질문에 [예]를 선택한 경우)</li></ul>
			</div>


			<table class="tableWrap">
				<colgroup>
					<col width="1%" />
					<col width="1%" />
					<col width="1%" />
					<col width="10%" />
					<col width="1%" />
					<col width="*" />
					<col width="*" />
					<col width="*" />
					<col width="*" />
				</colgroup>
				<tbody>	
					<tr>
						<td rowspan="21" style="text-align:center;">⑦</td>
						<td colspan="8">귀 법인에 실질적인 지배력(25% 초과 지분 직간접적 보유 포함)을 행사하는 해외 납세자의 성명, 출생국가, 생년월일, 주소 및 납세자등록번호<br>(SSN-Social Security Number 또는 ITIN-Individual Tax Identification Number)를 빠짐없이 기재하여 주시기 바랍니다.</td>
					</tr>					
					<tr>
						<th rowspan="2" colspan="2" style="text-align:center;">영문성명<br/>(대문자)</th>
						<th style="text-align:center;">성<br/>(Family Name)</th>
						<td colspan="3">
 							<input type="text" name="custLsNm1" id="custLsNm1" value="" alphaOnly="true" class="AXInput W200 na-5" />						 
						</td>	
						<th style="text-align:center;">출생국가(영문)</th>														
						<td>							
							<input type="text" name="birthCntry1" id="birthCntry1" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="birthCntryNm1" id="birthCntryNm1" value="" class="AXInput W80 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('1')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" >삭제</button>						
						</td>																
					</tr>
					<tr>												
						<th style="text-align:center;">명<br/>(Given Name)</th>
						<td colspan="3">
 							<input type="text" name="custFsNm1" id="custFsNm1" value="" alphaOnly="true" class="AXInput W200 na-5" />						 
						</td>							
						<th style="text-align:center;">생년월일</th>		
						<td>
							<div style="position:relative;" >
								<input type="text" name="birthDt1" id="birthDt1" value="" numberOnly="true" class="AXInput W200 na-5" />
							</div>						
						</td>			
					</tr>
					<tr>
						<th rowspan="3" colspan="2" style="text-align:center;">현재 거주지<br/>주소 (영문)</th>					
						<th style="text-align:center;">국가코드</th>
						<td colspan="5">							
							<input type="text" name="cntryCd1" id="cntryCd1" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="cntryCdNm1" id="cntryCdNm1" value="" class="AXInput W150 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('1')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" >삭제</button>						
						</td>							
					</tr>				
					<tr>										
						<th style="text-align:center;">주소</th>
						<td colspan="5">
							<input type="text" name="baseAddr1" id="baseAddr1" value="" alphaOnly="true" class="AXInput na-5" style="width:80%"/>						
						</td>							
					</tr>
					<tr>										
						<th style="text-align:center;">상세주소</th>
						<td colspan="5">
							<input type="text" name="dtlAddr1" id="dtlAddr1" value="" alphaOnly="true" class="AXInput na-5" style="width:80%"/>
							<button class="AXButtonSmall Gray" type="button" id="btn_search" >영문변환</button>						
						</td>							
					</tr>		
					<!-- <tr>										
						<th colspan="3">개인법인 구분</th>
						<td colspan="5">
							<input name="custKnd1" class="unselectableRadio na-5" id="custKnd1_1" type="radio" value="1"><label class="labelNone" for="custKnd1_1">개인</label>&nbsp;
							<input name="custKnd1" class="unselectableRadio na-5" id="custKnd1_2" type="radio" value="2"><label class="labelNone" for="custKnd1_2">법인</label>
						</td>							
					</tr> -->
					<tr>
						<th colspan="4" style="text-align:center;">조세목적상 거주지국(영문)</th>					
						<th colspan="2" style="text-align:center;">납세자번호(TIN: SSN 또는 ITIN)</th>
						<th colspan="2" style="text-align:center;">납세자번호 미기재 사유 선택(√)</th>							
					</tr>
					<tr>
						<td style="text-align:center;"><b>1</b></td>					
						<td colspan="3">
							<input type="text" name="taxCntryCd11" id="taxCntryCd11" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="taxCntryCdNm11" id="taxCntryCdNm11" value="" class="AXInput W70 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('11')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" >삭제</button>						
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="text" name="tinNo11" id="tinNo11" value="" numberAlpha="true" class="AXInput W200 na-5" maxlength="30" />						
						</td>
						<td colspan="2"  style="text-align:center;">							
							<input type="radio" id="unrptKnd111" name="unrptKnd11" class="unselectableRadio na-5" style="" value="01"   /><label for="unrptKnd111" class="labelNone">미발급 국가</label>&nbsp;
							<input type="radio" id="unrptKnd112" name="unrptKnd11" class="unselectableRadio na-5" style="" value="02"   /><label for="unrptKnd112" class="labelNone">조세당국이 요구하지 않음</label>&nbsp;
							<input type="radio" id="unrptKnd113" name="unrptKnd11" class="unselectableRadio na-5" style="" value="03"   /><label for="unrptKnd113" class="labelNone">미취득</label>
						</td>						
					</tr>					
					<tr>
						<td style="text-align:center;"><b>2</b></td>					
						<td colspan="3">
							<input type="text" name="taxCntryCd12" id="taxCntryCd12" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="taxCntryCdNm12" id="taxCntryCdNm12" value="" class="AXInput W70 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('12')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" >삭제</button>						
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="text" name="tinNo12" id="tinNo12" value="" numberAlpha="true" class="AXInput W200 na-5" maxlength="30" />						
						</td>
						<td colspan="2"  style="text-align:center;">							
							<input type="radio" id="unrptKnd121" name="unrptKnd12" class="unselectableRadio na-5" style="" value="01"   /><label for="unrptKnd121" class="labelNone">미발급 국가</label>&nbsp;
							<input type="radio" id="unrptKnd122" name="unrptKnd12" class="unselectableRadio na-5" style="" value="02"   /><label for="unrptKnd122" class="labelNone">조세당국이 요구하지 않음</label>&nbsp;
							<input type="radio" id="unrptKnd123" name="unrptKnd12" class="unselectableRadio na-5" style="" value="03"   /><label for="unrptKnd123" class="labelNone">미취득</label>
						</td>							
					</tr>					
					<tr>
						<td colspan="4" style="text-align:center;"><b>미기재 사유가 '미취득'인 경우<br/> 사유를 기재하여 주십시오</b></td>					
						<td colspan="4">
							<input type="text" name="unrptRsn1" id="unrptRsn1" value="" class="AXInput na-5" style="width:450px"/>						
						</td>											
					</tr>		
					
					<tr>
						<th rowspan="2" colspan="2" style="text-align:center;">영문성명<br/>(대문자)</th>
						<th style="text-align:center;">성<br/>(Family Name)</th>
						<td colspan="3">
 							<input type="text" name="custLsNm2" id="custLsNm2" value="" alphaOnly="true" class="AXInput W200 na-5" />	
						</td>	
						<th style="text-align:center;">출생국가(영문)</th>														
						<td>							
							<input type="text" name="birthCntry2" id="birthCntry2" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="birthCntryNm2" id="birthCntryNm2" value="" class="AXInput W80 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('1')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" >삭제</button>						
						</td>			
					</tr>
					<tr>												
						<th style="text-align:center;">명<br/>(Given Name)</th>
						<td colspan="3">
 							<input type="text" name="custFsNm2" id="custFsNm2" value="" alphaOnly="true" class="AXInput W200 na-5" />						 
						</td>							
						<th style="text-align:center;">생년월일</th>		
						<td>
							<div style="position:relative;" >
								<input type="text" name="birthDt2" id="birthDt2" value="" numberOnly="true" class="AXInput W200 na-5" />
							</div>							
						</td>			
					</tr>
					<tr>
						<th rowspan="3" colspan="2" style="text-align:center;">현재 거주지<br/>주소 (영문)</th>					
						<th style="text-align:center;">국가코드</th>
						<td colspan="5">							
							<input type="text" name="cntryCd2" id="cntryCd2" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="cntryCdNm2" id="cntryCdNm2" value="" class="AXInput W150 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('2')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" >삭제</button>						
						</td>							
					</tr>				
					<tr>										
						<th style="text-align:center;">주소</th>
						<td colspan="5">
							<input type="text" name="baseAddr2" id="baseAddr2" value="" alphaOnly="true" class="AXInput na-5" style="width:80%"/>						
						</td>							
					</tr>
					<tr>										
						<th style="text-align:center;">상세주소</th>
						<td colspan="5">
							<input type="text" name="dtlAddr2" id="dtlAddr2" value="" alphaOnly="true" class="AXInput na-5" style="width:80%"/>
							<button class="AXButtonSmall Gray" type="button" id="btn_search" >영문변환</button>						
						</td>							
					</tr>
					<!-- <tr>										
						<th colspan="3">개인법인 구분</th>
						<td colspan="5">
							<input name="custKnd2"  class="unselectableRadio na-5" id="custKnd2_1" type="radio" value="1"><label class="labelNone" for="custKnd2_1">개인</label>&nbsp;
							<input name="custKnd2" class="unselectableRadio na-5" id="custKnd2_2" type="radio" value="2"><label class="labelNone" for="custKnd2_2">법인</label>
						</td>							
					</tr> -->
					<tr>
						<th colspan="4" style="text-align:center;">조세목적상 거주지국(영문)</th>					
						<th colspan="2" style="text-align:center;">납세자번호(TIN: SSN 또는 ITIN)</th>
						<th colspan="2" style="text-align:center;">납세자번호 미기재 사유 선택(√)</th>							
					</tr>
					<tr>
						<td style="text-align:center;"><b>1</b></td>					
						<td colspan="3">
							<input type="text" name="taxCntryCd21" id="taxCntryCd21" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="taxCntryCdNm21" id="taxCntryCdNm21" value="" class="AXInput W80 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('21')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" >삭제</button>						
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="text" name="tinNo21" id="tinNo21" value="" numberAlpha="true" class="AXInput W200 na-5" maxlength="30" />						
						</td>
						<td colspan="2" style="text-align:center;">							
							<input type="radio" id="unrptKnd211" name="unrptKnd21" class="unselectableRadio na-5" style="" value="01"   /><label for="unrptKnd211" class="labelNone">미발급 국가</label>&nbsp;
							<input type="radio" id="unrptKnd212" name="unrptKnd21" class="unselectableRadio na-5" style="" value="02"   /><label for="unrptKnd212" class="labelNone">조세당국이 요구하지 않음</label>&nbsp;
							<input type="radio" id="unrptKnd213" name="unrptKnd21" class="unselectableRadio na-5" style="" value="03"   /><label for="unrptKnd213" class="labelNone">미취득</label>
						</td>						
					</tr>					
					<tr>
						<td style="text-align:center;"><b>2</b></td>					
						<td colspan="3">
							<input type="text" name="taxCntryCd22" id="taxCntryCd22" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="taxCntryCdNm22" id="taxCntryCdNm22" value="" class="AXInput W80 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('22')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" >삭제</button>						
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="text" name="tinNo22" id="tinNo22" value="" numberAlpha="true" class="AXInput W200 na-5" maxlength="30" />						
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="radio" id="unrptKnd221" name="unrptKnd22" class="unselectableRadio na-5" style="" value="01"   /><label for="unrptKnd221" class="labelNone">미발급 국가</label>&nbsp;
							<input type="radio" id="unrptKnd222" name="unrptKnd22" class="unselectableRadio na-5" style="" value="02"   /><label for="unrptKnd222" class="labelNone">조세당국이 요구하지 않음</label>&nbsp;
							<input type="radio" id="unrptKnd223" name="unrptKnd22" class="unselectableRadio na-5" style="" value="03"   /><label for="unrptKnd223" class="labelNone">미취득</label>							
						</td>							
					</tr>					
					<tr>
						<td colspan="4" style="text-align:center;"><b>미기재 사유가 '미취득'인 경우<br/> 사유를 기재하여 주십시오</b></td>					
						<td colspan="4">
							<input type="text" name="unrptRsn2" id="unrptRsn2" value="" class="AXInput na-5" style="width:450px"/>						
						</td>											
					</tr>										
				</tbody>
			</table>

	
		<div class="mt40" style="clear: both;"></div>
	</div>
</div>