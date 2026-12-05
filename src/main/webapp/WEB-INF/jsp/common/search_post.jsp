<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
<style type="text/css">
#grid00_AX_tbody tr td:nth-child(1) > .bodyTdText, #grid00_AX_tbody tr td:nth-child(1) > .bodyTdText {
	color: #00f;
}
</style>
<script type="text/javascript">
//<![CDATA[
$(document).ready(function() {
	grid00 = createGrid00();
	//if($('#cntryCdNm1').val() != '') {
		//loadGrid00(1, $('#cntryCd1').val(), $('#cntryCdNm1').val());
	//}
	
	$(document).on('keydown', '.search', function(e) {
		if (e.keyCode == 13) {
			goSearch();
		}
	});
	
	loadSiDo();
	
	$('#dSido').change(function() {
		setDCity();
	});
});

var CITY = [];
var CITY_DORO = [];

function loadSiDo() {
	var param = {};
	$.ajax({
		url: '/mng/common/search_post_sido_data.do'
		, type: 'post'
		, data: param
		, success: function(data) {			
			$('#dSido optiopn').remove();
			//$('#jSigungu optiopn').remove();
			
			CITY = data.siList;
			CITY_DORO = data.siListDoro;
			
			var doList = data.doList;
			
			var doListDoro = data.doListDoro;
			for(var i=0; i<doListDoro.length; i++) {
//				var oOption = $('<option value="' + doListDoro[i].doNm + '" />').text(doListDoro[i].doNm);
//				oOption.appendTo($('#jSido'));
				var oOption1 = $('<option value="' + doListDoro[i].doNm + '" />').text(doListDoro[i].doNm);
				oOption1.appendTo($('#dSido'));
			}
			
			setDCity();
		}
	});
}


function setDCity() {
	var doNm;
	doNm = $('#dSido').val();
	$('#dSigungu option').remove();
	for (var i=0; i<CITY_DORO.length; i++) {
		if (CITY_DORO[i].doNm == doNm) {
			var cityNm = CITY_DORO[i].cityNm;
			var oOption = $('<option value="' + cityNm + '" />').text(cityNm);
			oOption.appendTo($('#dSigungu'));
		}
	}
}

var grid00;

function createGrid00() {
	var colGroup = [
		{key:"zip", label:"우편번호", width:"40", align:'center',},//80
		{key:"doNm", label:"시/도", width:"60",},//100
		{key:"cityNm", label:"시군구", width:"90",},//100
		{key:"dongNm", label:"동", width:"120",},//150
		{key:"adrAdrs", label:"상세주소", width:"150",},//100
		{key:"engAdrs", label:"상세주소", width:"0"}//100 2020.06.11
	];
	
	var axConfig = {
		targetID: 'grid00'
		, colGroup: colGroup
		, height: '380'
		, sort: true
		, page: {
            display: false,
            paging: false,
            status:{formatter: null},
            //onchange: goPage
        }
        , body: {
        	onclick: function(e) {
        		<c:choose>
					<c:when test="${param.pop eq 'Y' }">
						opener.goSelectAddr(this.item);
						window.close();
					</c:when>					
					<c:otherwise>
						parent.goSelectAddr(this.item);
						<c:if test="${!empty param.modal_name}">
						//모달닫기
    					parent.${param.modal_name}.close();
						</c:if>						
					</c:otherwise>
				</c:choose> 			
        	}
        	, onscrollend: function(e) {
        		//console.log(e, this);
        	}
        }
	};
	var grid = createGrid(axConfig);
	return grid;
}

function loadGrid00(param) {
	//var param = {cntryCd:cntryCd, cntryCdNm:cntryCdNm, pageNo:pageNo};
	$.ajax({
		url: '/mng/common/search_post_data.do'
		, type: 'post'
		, data: param
		, success: function(gridData) {
//			grid00.page.pageNo = pageNo;
			grid00.setData(gridData);
			//console.log(gridData);
		}
	});
}

function goSearch() {
	var addrType = $('input[name=addrType]:checked').val();
	var sido, sigungu, keyword;
	
	if (addrType == 'j') {		
		keyword = $('#jKeyword').val();
		if (keyword == '') {
			alert('동명을 입력하세요.');
			return;
		}
	} else if (addrType == 'd') {
		sido = $('#dSido option:selected').val();
		sigungu = $('#dSigungu option:selected').val();
		keyword = $('#dKeyword').val();
	}
	
	var param = {addrType:addrType, doNm:sido, cityNm:sigungu, dongNm:keyword};
	loadGrid00(param);
}
//]]>
</script>
</head>

<body>

	<!-- /popup -->
	<div class="popup">
		<div class="head">
			우편번호 검색
			<c:if test="${param.pop eq 'Y'}">
			<a class="closeBtn" href="javascript:window.close();" style="position: absolute; right: 0px; top: 0px; display: block; width: 38px; height: 38px; background: url('/axisj-1.1.2/ui/arongi/images/dx-modal-close.png') no-repeat; border: 1px solid #a6a6a6; overflow: hidden; text-indent: -1000px; cursor: pointer;">닫기</a>
			</c:if>
		</div>
		<div class="popCont">
		
		
			<form name="listForm" id="listForm" method="post" action="/mng/common/search_nation_page.do">
			<input type="hidden" name="sCntryCd" id="sCntryCd" value="${param.cntryCd}"/>
			<input type="hidden" name="sCntryCdNm" id="sCntryCdNm" value="${param.cntryCdNm}"/>
			<input type="hidden" name="pVal" id="pVal" value="${param.pVal}"/>
			
			<div class="searchWrap" style="min-width:400px;">
				<table>
					<tr>
					 <td>
						<table>
							<tr>
							<th class="condition"><input type="radio" name="addrType" id="addrType0" value="j" class="AXRadio" checked="checked" /> <label for="addrType0">지번</label></th>
							<th class="condition">동명</th>
							<td colspan="3">
								<input type="text" name="jKeyword" id="jKeyword" value="" class="AXInput search" style="width:98%;ime-mode:active;"/>
							</td>
							</tr>
							
							<tr>
							<th class="condition" rowspan="2"><input type="radio" name="addrType" id="addrType1" value="d" class="AXRadio" /> <label for="addrType1">도로명</label></th>
							<th class="condition">시도</th>
							<td>
								<select id="dSido" name="dSido" class="AXSelect W100">
								</select>
							</td>
							<th class="condition">시군구</th>
							<td>
								<select id="dSigungu" name="dSigungu" class="AXSelect W200">
								</select>
							</td>
							</tr>
							<tr>
							<th class="">검색어</th>
							<td colspan="3">
								<input type="text" name="dKeyword" id="dKeyword" value="" class="AXInput search" style="width:98%;ime-mode:active;"/>
							</td>
							</tr>
						</table>
					 </td>
					 <td>
					 	<button class="AXButton Blue" type="button" id="btn_search" onclick="goSearch();"><spring:message code='button.search' /></button>
					 </td>
					 </tr>
				 </table>
			</div>
			</form>
			
			<!----- /subTitle ----->
			<div class="subTitle">
				<ul>				
				</ul>
			</div>
			<!----- //subTitle ----->
			
			<div class="gridWrap" id="grid00"></div>
			<!--
			<div style="overflow-y: scroll; height: 320px;">
			</div>
			-->
			<div id="printout"></div>

		</div>
	</div>
	<!-- //popup -->

</body>
</html>