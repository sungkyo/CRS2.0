<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html>
<head>
<title><%=sulutionOwnerName%> FATCA & CRS</title>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">  
<meta http-equiv="X-UA-Compatible" content="IE=Edge">
<link rel="shortcut icon" href="/images/hmc_logo.ico" type="image/x-icon" />
<link rel="icon" href="/images/hmc_logo.ico" type="image/x-icon" />
<link rel="apple-touch-icon-precomposed" sizes="114x114" href="/images/hmc_logo.png" />
<link rel="apple-touch-icon-precomposed" href="/images/hmc_logo.png" />
<meta property="og:image" content="/images/hmc_logo.png" />
<meta property="og:site_name" content="<%=sulutionOwnerName%> FATCA&CRS 시스템" />
<meta property="og:description" id="meta_description" content="<%=sulutionOwnerName%> FATCA&CRS 시스템" />
<title><%=sulutionOwnerName%> FATCA&CRS 시스템</title>

<link type="text/css" rel="stylesheet" href="/css/common.css">
<link rel="stylesheet" type="text/css" href="/axisj-1.1.2/ui/arongi/AXButton.css" />
<script type="text/javascript" src="/script/jquery-1.11.3.min.js"></script>
    
<script type="text/javascript">
	
	//JQusery Ready
	$(document).ready(function(){
		//console.log("JQuery Ready!");	
	});
	
	//페이지이동
	function goUrl(url){
		location.href = url;
	}

</script>
</head>

<body>
<!-- /modalMask -->
<div class="modalMask open" id="revisionlink" style="display:none">
	<div class="bg"></div>
	<div class="favCont">
		<a href="javascript:toggleD(revisionlink)">close</a>
		<p></p>
		<ul>
			<li class="tit">주요메뉴</li>
			<li><a href="#none">메뉴명 1</a></li>
			<li><a href="#none">메뉴명 2</a></li>
			<li><a href="#none">메뉴명 3</a></li>
			<li><a href="#none">메뉴명 4</a></li>
			<li><a href="#none">메뉴명 5</a></li>
			<li><a href="#none">메뉴명 6</a></li>
			<li><a href="#none">메뉴명 7</a></li>
		</ul>
	</div>
</div><!-- //modalMask -->

    <!-- /Header -->
   	<%@ include file="/WEB-INF/jsp/include/common_gnb.jsp" %>
    <!-- //END Header -->

	<!-- /container -->
    <div id="mainContent">
		<ul class="private_dash">
			<li><strong>${userVO.empNm}</strong>님 / <small>${userVO.empNo}</small><span>${userVO.brchNm}</span></li>						
		</ul>
		
		<div class="dashbox">
						<table class="tableWrap">
							<colgroup>
								<col width="10%" />
								<col width="10%" />
								<col width="10%" />
								<col width="10%" />
								<col width="10%" />
								<col width="10%" />
								<col width="10%" />
								<col width="10%" />
								<col width="10%" />
								<col width="10%" />
							</colgroup>						
							<tbody>
								<tr>
									<th colspan="2" rowspan="2" style="text-align: center; padding-right: 5px;">지점</th>
									<th colspan="2" style="text-align: center; padding-right: 5px;">외국인 계좌수</th>
									<th colspan="2" style="text-align: center; padding-right: 5px;">외국인 의심 계좌수</th>
									<th colspan="2" style="text-align: center; padding-right: 5px;">실사 완료 계좌</th>
									<th colspan="2" style="text-align: center; padding-right: 5px;">실사 미시행 계좌</th>
								</tr>
								<tr>
									<th style="text-align: center; padding-right: 5px;">개인</th>
									<th style="text-align: center; padding-right: 5px;">법인</th>
									<th style="text-align: center; padding-right: 5px;">개인</th>
									<th style="text-align: center; padding-right: 5px;">법인</th>
									<th style="text-align: center; padding-right: 5px;">개인</th>
									<th style="text-align: center; padding-right: 5px;">법인</th>
									<th style="text-align: center; padding-right: 5px;">개인</th>
									<th style="text-align: center; padding-right: 5px;">법인</th>
								</tr>
								<tr>
									<td rowspan="2" style="text-align: center; padding-right: 5px;">구분</th>
									<td style="text-align: center; padding-right: 5px;">FATCA</th>
									<td style="text-align: center;">${totMap.cnt1 }</td>
									<td style="text-align: center;">${totMap.cnt3 }</td>
									<td style="text-align: center;">${totMap.cnt5 }</td>
									<td style="text-align: center;">${totMap.cnt7 }</td>
									<td style="text-align: center;">${totMap.cnt9 }</td>
									<td style="text-align: center;">${totMap.cnt11 }</td>
									<td style="text-align: center;">${totMap.cnt13 }</td>
									<td style="text-align: center;">${totMap.cnt15 }</td>
								</tr>
								<tr>
									<td style="text-align: center; padding-right: 5px;">CRS</th>
									<td style="text-align: center;">${totMap.cnt2 }</td>
									<td style="text-align: center;">${totMap.cnt4 }</td>
									<td style="text-align: center;">${totMap.cnt6 }</td>
									<td style="text-align: center;">${totMap.cnt8 }</td>
									<td style="text-align: center;">${totMap.cnt10 }</td>
									<td style="text-align: center;">${totMap.cnt12 }</td>
									<td style="text-align: center;">${totMap.cnt14 }</td>
									<td style="text-align: center;">${totMap.cnt16 }</td>
								</tr>
								<tr>
									<td colspan="2" style="text-align: center; padding-right: 5px;">조회지점</td>
									<td style="text-align: center;">${totMap.cnt17 }</td>
									<td style="text-align: center;">${totMap.cnt18 }</td>
									<td style="text-align: center;">${totMap.cnt19 }</td>
									<td style="text-align: center;">${totMap.cnt20 }</td>
									<td style="text-align: center;">${totMap.cnt21 }</td>
									<td style="text-align: center;">${totMap.cnt22 }</td>
									<td style="text-align: center;">${totMap.cnt23 }</td>
									<td style="text-align: center;">${totMap.cnt24 }</td>
								</tr>
							</tbody>
						</table>
				</div>
		
		
		<%-- <div class="dashbox">
			<div>
				<h3><img src="/images/common/tit_fatca.png" alt="fatca"/></h3>
				<div>
					 <ul class="dash_gh" style="font-size: 14px;">
						<li class="hd">
							<p>실사대상</p>
							<p>${fatcaMap.tot } <span style="font-size: 11px;">건</span></p>
						</li>
						<li>
							<p>실사완료</p>
							<p>${fatcaMap.cplt_y_cnt } <span style="font-size: 11px;">건</span></p>
						</li>
						<li>
							<p>실사진행중</p>
							<p>${fatcaMap.cplt_n_cnt } <span style="font-size: 11px;">건</span></p>
						</li>
						<li class="end">
							<p>실사잔여일</p>
							<p>${fatcaMap.diff_day } <span style="font-size: 11px;">일</span></p>
						</li>
					</ul> 
					<div class="noti_box">
						<ul>
							<li class="hd">FATCA 실사정보 및 신고요건</li>
							<li class="end">[ 보고대상계좌 ]</li>
						</ul>
						<table class="dash_tbs2">
							<colgroup>
								<col width="15%" />
								<col width="*" />
							</colgroup>						
							<tbody>
								<tr>
									<th style="text-align: right; padding-right: 5px;">실사정보</th>
									<td>
										<p>· 보고년월 : ${fatcaMap.rpt_ym_nm }</p>
										<p>· 실사수행 기간 : ${fatcaMap.ddlg_st_dt_nm } ~ ${fatcaMap.ddlg_nd_dt_nm }</p>
									</td>
								</tr>
								<tr>
									<th style="text-align: right; padding-right: 5px;">개인</th>
									<td>
										<p>· 기존계좌는 5만불 초과(보험 및 연금은 25만불 초과)</p>
										<p>· 신규예금 및 보험계좌는 5만불 초과(기타 계좌는 한도 없음)</p>
									</td>
								</tr>
								<tr>
									<th style="text-align: right; padding-right: 5px;">법인</th>
									<td>
										<p>· 기존계좌는 '14.6월말 25만불 초과 및 후속년도 말 100만불 초과</p>
										<p>· 신규계좌는 모든 계좌</p>
									</td>
								</tr>
							</tbody>
						</table>
					</div>
					<div class="dash_btnzone">
						<button class="AXButton Sky" type="button" onclick="goUrl('/target/user/list.do?s_isforward=Y&s_rpt_ym=${fatcaMap.rpt_ym }&s_rpt_trty_dscd=01'); return false;">실사대상고객 관리</button>
						<button class="AXButton Sky" type="button" onclick="goUrl('/due/due/list.do'); return false;">본인확인서 관리</button>
					</div>
				</div>
			</div>

			<div>
				<h3><img src="/images/common/tit_crs.png" alt="crs"/></h3>
				<div>
					<%-- <ul class="dash_gh" style="font-size: 14px;">
						<li class="hd">
							<p>실사대상</p>
							<p>${crsMap.tot } <span style="font-size: 11px;">건</span></p>
						</li>
						<li>
							<p>실사완료</p>
							<p>${crsMap.cplt_y_cnt } <span style="font-size: 11px;">건</span></p>
						</li>
						<li>
							<p>실사진행중</p>
							<p>${crsMap.cplt_n_cnt } <span style="font-size: 11px;">건</span></p>
						</li>
						<li class="end">
							<p>실사잔여일</p>
							<p>${crsMap.diff_day } <span style="font-size: 11px;">일</span></p>
						</li>
					</ul> 
					<div class="noti_box">
						<ul>
							<li class="hd">CRS 실사정보 및 신고요건</li>
							<li class="end">[ 보고대상계좌 ]</li>
						</ul>
						<table class="dash_tbs2">
							<colgroup>
								<col width="15%" />
								<col width="*" />
							</colgroup>						
							<tbody>
								<tr>
									<th style="text-align: right; padding-right: 5px;">실사정보</th>
									<td>
										<p>· 보고년월 : ${crsMap.rpt_ym_nm }</p>
										<p>· 실사수행 기간 : ${crsMap.ddlg_st_dt_nm } ~ ${crsMap.ddlg_nd_dt_nm }</p>
									</td>
								</tr>
								<tr>
									<th style="text-align: right; padding-right: 5px;">개인</th>
									<td>
										<p>· 모든계좌</p>
										<p>&nbsp;</p>
									</td>
								</tr>
								<tr>
									<th style="text-align: right; padding-right: 5px;">법인</th>
									<td>
										<p>· 기존계좌는 '15.12월말 및 후속년도 말 25만불 초과</p>
										<p>· 신규계좌는 모든 계좌</p>
									</td>
								</tr>
							</tbody>
						</table>
					</div> 
					<div class="dash_btnzone">
						<button class="AXButton Sky" type="button" onclick="goUrl('/target/user/list.do?s_isforward=Y&s_rpt_ym=${crsMap.rpt_ym }&s_rpt_trty_dscd=02'); return false;">실사대상고객 관리</button>
						<button class="AXButton Sky" type="button" onclick="goUrl('/due/due/list.do'); return false;">본인확인서 관리</button>
					</div>
				</div>
			</div>
		</div>--%>
		<!-- /visual -->
		<div class="visual">
			<p>현 시스템은 다자간금융전달정보 서비스와 관련되어 인가된 사용자에 한해 사용할 수 있습니다.<br />비 인가자의 불법적인 접근시도는 본 ionsoft 보안업무취급규정 또는 관련 국내법에 의해 처벌받을 수 있습니다.</p>		
		</div><!-- //visual -->
		
    </div><!-- //container -->  
			
	<!--footer부분-->	
	<%@ include file="/WEB-INF/jsp/include/common_footer.jsp" %>	
</body>
</html>