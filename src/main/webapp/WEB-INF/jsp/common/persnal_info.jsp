<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
<script type="text/javascript">
var grid01, grid03;

/**
* 동일인 의심 그리드 생성
*/
function createGrid01() {
	//<!-- 의심: 고객번호 고객명 내외국인구분 국가코드 생년월일 / 핸드폰 전화번호 자택주소 관리지점명 상세 -->
	//<!-- 동일: 고객번호 고객명 내외국인구분 국가코드 생년월일 / 핸드폰 전화번호 자택주소 관리지점명 등록일자 최종수정일자 상세 -->

	var colGroup = [		
		{key:'custNo', label:'고객번호', width:'100', align:'center'},
		{key:'custNm', label:'고객명', width:'100'},
		{key:'btnDetail', label:'상세보기', width:'100', align:'center', formatter:function(){
			return '<button type="button" class="AXButton Blue btnDetail" data-cust-no="' + this.item.custNo + '">상세보기</button>';
		}},
		{key:'cntryKndNm', label:'내외국인구분', width:'100', align:'center'},
		{key:'cntryCdNm', label:'국적', width:'100'},
		{key:'birthDt', label:'생년월일', width:'100', align:'center', formatter:function() {return dateFormatter(this);}},

		{key:'mblNo', label:'핸드폰', width:'120'},
		{key:'telNo', label:'전화번호', width:'120'},
		{key:'homeAddr', label:'자택주소', width:'200'},
		{key:'mgBrchNm', label:'관리지점', width:'100', align:'center'},
		{key:'fstDt', label:'등록일자', width:'100'},

		{key:'lstDt', label:'최종수정일자', width:'100'}		
	];

	var axConfig = {
		targetID: 'grid01'
		, colGroup: colGroup
		, height: 200
		/*
		, page: {
			display: true,
			paging: true,
			status:{formatter: null},
			onchange: goPage
		}
		*/
		, body: {
			onclick: function(e) {

			}
		}
	};
	var grid = createGrid(axConfig);
	return grid;
}

/**
 * 동일인
 */
function loadGrid01(param0) {
	var param = $.extend($('#grid01').data('param'), param0);
	$('#grid01').data('param', param);

	$.ajax({
		url: '/target/frEst/search_psnr_data.do'
		, type: 'post'
		, data: param
		, success: function(gridData) {
			if (gridData.list.length > 0) {
				var custNo = $('#custNo').val();
				<%-- 본인은 리스트에서 제거 --%>
				for (var i=0; i<gridData.list.length; i++) {
					if (custNo == gridData.list[i].custNo) {
						gridData.list.splice(i,1);
						break;
					}
				}
			}

			grid01.setData(gridData);
		}
	});
}

/**
 * 고객기본정보변경로그 그리드
 */
function createGrid02() {
	var colGroup = [
		{key:'rnum', label:'번호', width:'80', align:'center'},
		{key:'chCd', label:'변경코드', width:'100', align:'center'},
		{key:'preField', label:'변경전내용', width:'300'},
		{key:'afterField', label:'변경후내용', width:'300'},
		{key:'procsDt', label:'처리일자', width:'100', align:'center', formatter:function() {return dateFormatter(this);}},
	];

	var axConfig = {
		targetID: 'grid02'
		, colGroup: colGroup
		, height: 'auto'
		, body: {
			onclick: function(e) {
			}
		}
	};
	var grid = createGrid(axConfig);
	return grid;
}

function loadGrid02() {
	var param = {custNo: $('#custNo').val()};

	$.ajax({
		url: '/target/frEst/search_cust_ch_log_data.do'
		, type: 'post'
		, data: param
		, success: function(gridData) {
			if (gridData.list.length > 3) {
				var list = gridData.list.splice(0,3);
				gridData.list = list;
			}
			grid02.setData(gridData);
		}
	});
}

/**
 * 대리인정보
 */
function createGrid03() {
	var colGroup = [
		{key:'rnum', label:'번호', width:'50', align:'center'},
		{key:'reprsntNm', label:'대리인명', width:'100'},
		{key:'reprsntAddr', label:'대리인주소', width:'300', formatter:function() {return this.item.reprsntAddr + " " + this.item.reprsntDtlAddr}},
		{key:'reprsntTel', label:'대리인연락처', width:'150', align:'center'}		
	];

	var axConfig = {
		targetID: 'grid03'
		, colGroup: colGroup
		, height: 100
		, body: {
			onclick: function(e) {
			}
		}
	};
	var grid = createGrid(axConfig);
	return grid;
}

function loadGrid03() {
	var param = {custNo: $('#custNo').val()};

	$.ajax({
		url: '/target/frEst/cust_reprsnt.do'
		, type: 'post'
		, data: param
		, success: function(gridData) {
			if (gridData.list.length > 0) {
				grid03.setList(gridData.list);
			}
		}
	});
}

//<![CDATA[
$(document).ready(function() {
	
	var param = {custNo: $('#custNo').val(), rptYm:$("#rptYm").val()};
	
	grid01 = createGrid01();
  	grid02 = createGrid02();
  	grid03 = createGrid03();
  	
  	loadGrid01(param);
  	loadGrid02();
  	loadGrid03();
	
	$(document).on('click', '.btnDetail', function(e) {
		var custNo = $(this).data('cust-no');
		var rptYm  = $("#rptYm").val();
		var win = window.open('/mng/common/persnal_info.do?pop=Y&custNo=' + custNo + "&rptYm=" + rptYm, 'detail', 'width=1000, height=620, location=no, menubar=no, resizable=no, toolbar=no, scrollbars=yes');
		//var win = window.open('/target/frEst/search_cust_ch_log_list.do?custNo=' + $('#custNo').val(), 'more', 'width=850, height=620, location=no, menubar=no, resizable=no, toolbar=no');
	});
	
	$(document).on('click', '.btnMore', function(e) {
		var win = window.open('/target/frEst/search_cust_ch_log_list.do?custNo=' + $('#custNo').val(), 'more', 'width=850, height=620, location=no, menubar=no, resizable=no, toolbar=no, scrollbars=yes');		
	});
	
	<%-- 기준년도 삭제로 주석 처리함 (2016.10.27-shyoun) 
	setMatAcc();
	--%>
	
	if($("#birthdt").text()!=""){
		$("#birthdt").text(dateFormat($("#birthdt").text()));
	}	
	if($("#repay").text()!=""){
		$("#repay").text(numberWithCommas($("#repay").text()));
	}
	if($("#repayUsd").text()!=""){
		$("#repayUsd").text(numberWithCommas($("#repayUsd").text()));
	}
	if($("#duedt").text()!=""){
		$("#duedt").text(dateFormat($("#duedt").text()));
	}
	if($("#procsdt").text()!=""){
		$("#procsdt").text(dateFormat($("#procsdt").text()));
	}
	if($("#lstdt").text()!=""){
		$("#lstdt").text(dateFormat($("#lstdt").text()));
	}
});

function uncooperative(){	  
	if(!confirm("비협조대상으로 변경하시겠습니까?")){			
		return false;
	}	
	
	$.ajax({
		url: "/target/dueChangeList/change_uncooperative.do",
		type : "post",
		dataType : "json",
		data : "custNo="+$("#custNo").val()+"&rptYm="+$("#rptYm").val(),
		timeout : 10000,
		success : function(result){				

			if(result.resultCode == "true"){
				//alert('a');
				alert(result.resultMsg);
				parent.fnObj.emptyList();
				parent.searchCustModal.close();
			}else{
				alert(result.resultMsg);
				//alert('b');
			} 
			
		},
		error:function(request, status, error){
			alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
		} 
	});		
}

/**
 * 계좌금액
 */
function setMatAcc() {
	var param = {custNo:$('#custNo').val(), rptYm:$('#rptYm').val()};
	$.ajax({
		url: '/mng/common/matAcc.do'
		, type: 'post'
		, data: param
		, success: function(data) {
			var matAccInfo = data.vo;
			
			var cnclPay = matAccInfo.cnclPay;			
			var cnclBal = matAccInfo.cnclBal;
			var pay = matAccInfo.pay;
			var bal = matAccInfo.bal;			
			var cnclPayUsd = matAccInfo.cnclPayUsd;			
			var cnclBalUsd = matAccInfo.cnclBalUsd;
			var payUsd = matAccInfo.payUsd;
			var balUsd = matAccInfo.balUsd;
			
			$("#cnclPay").text("$ "+numberWithCommas(cnclPayUsd)+"(￦ "+numberWithCommas(cnclPay)+")");
			$("#cnclBal").text("$ "+numberWithCommas(cnclBalUsd)+"(￦ "+numberWithCommas(cnclBal)+")");
			$("#pay").text("$ "+numberWithCommas(payUsd)+"(￦ "+numberWithCommas(pay)+")");
			$("#bal").text("$ "+numberWithCommas(balUsd)+"(￦ "+numberWithCommas(bal)+")");
		}
	});	
}

/**
 * 천단위 콤마
 */
function numberWithCommas(x) {
	return x.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
}

//]]>
</script>
</head>

<body>
	<!-- /popup -->
	<div class="popup">
		<form name="viewForm" id="viewForm" method="post" action="">
			<input type="hidden" name="custNo" id="custNo" value="${param.custNo}"/>					
			<input type="hidden" name="rptYm" id="rptYm" value="${param.rptYm}"/>
		</form>
		
		<div class="head">
			개인고객상세정보
			<c:if test="${param.pop eq 'Y'}">
			<a class="closeBtn" href="javascript:window.close();" style="position: absolute; right: 0px; top: 0px; display: block; width: 38px; height: 38px; background: url('/axisj-1.1.2/ui/arongi/images/dx-modal-close.png') no-repeat; border: 1px solid #a6a6a6; overflow: hidden; text-indent: -1000px; cursor: pointer;">닫기</a>
			</c:if>
		</div>
		<div class="popCont">
		
			<!----- /subTitle ----->
			<div class="subTitle">
				<ul><li class="txt">기본정보</li></ul>
			</div>
			<!----- //subTitle ----->	
			<!----- /tableWrap ----->
			<table class="tableWrap">
				<colgroup>
					<col width="10%" /><col width="15%" /><col width="10%" /><col width="15%" /><col width="10%" /><col width="15%" /><col width="10%" /><col width="15%" />
				</colgroup>
				<tbody>				
					<tr>
						<th>고객번호</th>
						<td>
							${resultView.custNo}
						</td>
						<th>고객명</th>
						<td>
							${resultView.custNm}
						</td>
						<th>개인/법인구분</th>
						<td>
							${resultView.custKndNm}
						</td>
						<th>내외국인구분</th>
						<td>
							${resultView.cntryKndNm}
						</td>
					</tr>
					<tr>
						<th>국가코드</th>
						<td>
							${resultView.cntryCd}
						</td>
						<th>국가명</th>
						<td>
							${resultView.cntryCdNm}
						</td>
						<th>영문명</th>
						<td>
							${resultView.custEngNm}
						</td>
						<th>생년월일</th>
						<td>
							<span id="birthdt">${resultView.birthDt}</span>		
						</td>
					</tr>
					<tr>
						<th>전화번호</th>
						<td>
							${resultView.telNo}
						</td>
						<th>핸드폰번호</th>
						<td>
							${resultView.mblNo}
						</td>
						<!--  th>상환금액</th>
						<td align="right">
							$ <span id="repayUsd">${resultView.repayUsd}</span>(￦  <span id="repay">${resultView.repay}</span>)											
						</td -->
						<th>고객상태</th>
						<td colspan="3">
							${resultView.custStatNm}											
						</td>					
					</tr>
					<tr>
						<th>신규/기존<br/>고객여부</th>
						<td>
							${resultView.nwPrxNm}										
						</td>											
						<th>제출여부</th>
						<td>
							${resultView.dueChgYn}											
						</td>
						<th>최종 제출일자</th>
						<td colspan="3">
							<span id="duedt">${resultView.dueDt}</span>											
						</td>
					</tr>
					<tr>	
						<th>자택주소</th>
						<td colspan="7">
							${resultView.homeAddr}&nbsp;${resultView.homeDtlAddr}											
						</td>						
					</tr>		
					<tr>						
						<th>직장주소</th>
						<td colspan="7">
							${resultView.officeAddr}&nbsp;${resultView.officeDtlAddr}											
						</td>
					</tr>		
					<tr>	
						<th>영문주소</th>
						<td colspan="7">
							${resultView.engAddr}&nbsp;${resultView.engDtlAddr}											
						</td>												
					</tr>		
					
					
					<tr>
						<th>계좌번호</th>
						<td>
							${resultView.accNo}										
						</td>					
						<th>계좌계설지점</th>
						<td>
							${resultView.regBrchNm}										
						</td>	
						<th>실사관리지점</th>
						<td>
							${resultView.prcBrchNm}										
						</td>
						<th>실사담당자</th>
						<td>
							${resultView.procEmpNm}											
						</td>	
					</tr>
					
					<tr>
						<th>계좌최종변경일자</th>
						<td>
							<span id="procsdt">${resultView.procsDt}</span>											
						</td>
						<th>실사최종변경일자</th>
						<td colspan="5">
							<span id="lstdt">${resultView.lstDt}</span>											
						</td>
					</tr>
									
					<!-- 
					<tr>
						<th>개설지점</th>
						<td>
							${resultView.regBrchNm}										
						</td>					
						<th>관리지점</th>
						<td>
							${resultView.mgBrchNm}											
						</td>						
						<th>실사담당자</th>
						<td>
							${resultView.procsEmpnm}											
						</td>
						<th>최종변경일자</th>
						<td>
							<span id="procsdt">${resultView.procsDt}</span>											
						</td>
					</tr>
					-->
				</tbody>
			</table>
			<!----- //tableWrap ----->
			<!----- /subTitle ----->
			<div class="subTitle">
				<ul><li class="txt">대리인정보</li></ul>
			</div>			
			<!----- //subTitle ----->
			<div id="grid03"></div>
			<%-- 기준년도 삭제로 주석 처리함 (2016.10.27-shyoun)
			<!----- /subTitle - 계좌금액 ----->
			<div class="subTitle">
				<ul><li class="txt">계좌금액 (단위: USD)</li></ul>
			</div>
			<!----- //subTitle - 계좌금액 ----->	
			<!----- /tableWrap ----->
			<table class="tableWrap">
				<colgroup>
					<col width="25%" /><col width="25%" /><!-- col width="25%" /><col width="25%" / -->
				</colgroup>
				<tbody>				
					<tr>
						<th style="text-align:center;">해지전 지급액</th>
						<th style="text-align:center;">해지전 잔액</th>
						<th style="text-align:center;">지급이자액</th>
						<th style="text-align:center;">예금자산액</th>
					</tr>								
					<tr>											
						<td style="text-align:right;"><span id="cnclPay">&nbsp;</span></td>
						<td style="text-align:right;"><span id="cnclBal">&nbsp;</span></td>					
						<td style="text-align:right;"><span id="pay">&nbsp;</span></td>
						<td style="text-align:right;"><span id="bal">&nbsp;</span></td>											
					</tr>					
				</tbody>
			</table>
			<!----- //tableWrap ----->
			--%>
			
			<!----- 고객기본정보변경로그 ----->
			<div class="subTitle mb5" style="position:relative;">
				<ul><li class="txt mb5">고객기본정보변경로그</li></ul>
				<div style="position:absolute; top:10px; right:0px;">
					<button type="button" class="AXButton Blue btnMore">더보기</button>
				</div>
			</div>
			<div id="grid02"></div>
			
			<!----- 동일인 목록 ----->
			<div class="subTitle">
				<ul><li class="txt">동일인 목록</li></ul>
			</div>
			<div id="grid01"></div>
			
			<!----- /subTitle ----->
			<div class="subTitle">
				<ul><li class="txt">&nbsp;</li></ul>
			</div>
			<!----- //subTitle ----->	
			<c:if test="${param.pop eq 'Y'}">
			<div class="mt10 mb30" style="text-align:center;">
				<button type="button" class="AXButton Green btnClose" onclick="window.close();">닫기</button>
			</div>
			</c:if>
			<c:if test="${param.dueChange eq 'Y'}">
			<div class="mt10 mb30" style="text-align:center;">
				<button type="button" class="AXButton Blue btnClose" onclick="uncooperative();">비협조대상</button>
				<button type="button" class="AXButton DGray btnClose" onclick="parent.searchCustModal.close();">닫기</button>
			</div>
			</c:if>
		</div>
	</div>
	<!-- //popup -->

</body>
</html>