<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
<script type="text/javascript">
//<![CDATA[
$(document).ready(function() {
	grid00 = createGrid00();
	//if($('#cntryCdNm1').val() != '') {
	//	loadGrid00(1, $('#etc1').val(), $('#cntryCdNm1').val());
	//}
	
	$(document).on('keydown', '.searchEmp', function(e) {
		if (e.keyCode == 13) {
			goSearch();
		}
	});
});

var grid00;

function createGrid00() {
	var colGroup = [
		{key:"etc1", label:"국가코드", width:"80",
       		formatter: function(){
				//링크팝업일때 파란색 
				return '<font color="blue">'+this.item.etc1+'</font>';
			}
		},
		{key:"cntryCdNm", label:"국가명", width:"150",
       		formatter: function(){
				//링크팝업일때 파란색 
				return '<font color="blue">'+this.item.cntryCdNm+'</font>';
			}
		}
	];
	
	var axConfig = {
		targetID: 'AXGridTarget'
		, colGroup: colGroup
		, height: '380'
		, sort: true
		, page: {
            display: false,
            paging: false,
            status:{formatter: null},
            onchange: goPage
        }
        , body: {
        	onclick: function(e) {     
        		<c:choose>
					<c:when test="${param.pop eq 'Y' }">
						opener.goSelectNationNum(this.item,$("#pVal").val());
						window.close();
					</c:when>					
					<c:otherwise>
						parent.goSelectNationNum(this.item,$("#pVal").val());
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

function loadGrid00(pageNo, etc, cntryCdNm) {
	var actionURL = '/mng/common/search_nationnum_data.do';
	
	var param = {etc1:etc, cntryCdNm:cntryCdNm, pageNo:pageNo};
	$.ajax({
		//url: '/mng/common/search_nationnum_data.do'
		url: actionURL
		, type: 'post'
		, data: param
		, success: function(gridData) {
			grid00.page.pageNo = pageNo;
			grid00.setData(gridData);
		}
	});
}

function goPage(pageNo) {
	var cntryCd = $('#sEtc').val();
	var cntryCdNm = $('#sCntryCdNm').val();
	loadGrid00(pageNo, cntryCd, cntryCdNm);
}

function goSearch() {
	var cntryCd = $('#etc1').val();
	var cntryCdNm = $('#cntryCdNm1').val();

	//if (cntryCd == '' && cntryCdNm == '') {
	//	alert('국가코드 또는 국가명을 입력하세요.');
	//	return;
	//}
	
	$('#sEtc').val(cntryCd);
	$('#sCntryCdNm').val(cntryCdNm);
	
	loadGrid00(1, cntryCd, cntryCdNm);
}
//]]>
</script>
</head>

<body>

	<!-- /popup -->
	<div class="popup">
		<div class="head">
			국가번호 검색
			<c:if test="${param.pop eq 'Y'}">
			<a class="closeBtn" href="javascript:window.close();" style="position: absolute; right: 0px; top: 0px; display: block; width: 38px; height: 38px; background: url('/axisj-1.1.2/ui/arongi/images/dx-modal-close.png') no-repeat; border: 1px solid #a6a6a6; overflow: hidden; text-indent: -1000px; cursor: pointer;">닫기</a>
			</c:if>
		</div>
		<div class="popCont">
		
		
			<form name="listForm" id="listForm" method="post" action="/mng/common/search_nationnum_page.do">
			<input type="hidden" name="sEtc" id="sEtc" value="${param.etc1}"/>
			<input type="hidden" name="sCntryCdNm" id="sCntryCdNm" value="${param.cntryCdNm}"/>
			<input type="hidden" name="pVal" id="pVal" value="${param.pVal}"/>
			
			<div class="searchWrap" style="min-width:400px;">
				<table>
					<tr>
					 <td>
						<table>
							<tr>
							<th class="condition">국가번호</th>
							<td>
								<input type="text" name="etc1" id="etc1" value="${param.etc1}" class="AXInput W50 searchEmp" />
							</td>
							<th class="condition">국가명</th>
							<td>
								<input type="text" name="cntryCdNm1" id="cntryCdNm1" value="${param.cntryCdNm}" class="AXInput W100 searchEmp" />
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
			
			<div class="gridWrap" id="AXGridTarget"></div>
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