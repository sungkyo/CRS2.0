<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
	<!-- Resource 영역 -->
	<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
	
	<!-- Page Script 영역 -->
	<script type="text/javascript">
		
		//전역에서 객체 정의
		var _GRID1 = null;
		var _MODAL1 = new AXModal();
		
	
		//JQuery Ready
		$(document).ready(function() {
			//console.log("JQuery Ready!");	
			
			//그리드생성
			_GRID1 = createGrid1();
			
		});
	
		
		//그리드 생성
		function createGrid1() {
			
			//컬럼정의
			var colGroup = [
				 {key:"btch_prgm_step", label:"배치프로단계", width:"50", align:"center"} 
				,{key:'btch_step_nm', label:'배치프로그램단계', width:'120',align:'left'}
				,{key:'strt_dtm', label:'시작일자', width:'70', align:'center'}
				,{key:'end_dtm', label:'종료일자', width:'70', align:'center'}
				,{key:'diff_min', label:'소요시간(분)', width:'50', align:'right'}
				,{key:'stts_cod', label:'상태코드', width:'35', align:'center'}
				,{key:'rmks', label:'비고', width:'*', align:'left'}
			];
			
			//그리드 속성설정
			var axConfig = {
				targetID: '_GRID1'		//그리드을 생성할 element id 지정
				, colGroup: colGroup	//컬럼정의
                , colHeadTool: true 	//컬럼 tool 사용여부
                , sort: true 			//컬럼 정렬여부
                , fitToWidth: true 		//너비에 자동 맞춤
				, height: '600'			//높이지정
			};
			
			//그리드 생성
			var grid = createGrid(axConfig);
			return grid;
		}

	
		//조회
		function whenSubmit(){
			
			//그리드 데이타 로드
			_GRID1.setList({        		
				ajaxUrl:"/system/listlogBatch/btch_log_list_data.do", 
				ajaxPars: FormParam($("#form1")), 
				onLoad:function(){
					//console.log("Data Load");
				}
			});
			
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
		<form name="form1" id="form1" method="post" action="/ready/cntry/list.do">
			<input type="hidden" name="cntry_cd" id="cntry_cd" value="" />
			
			
			<div class="searchWrap">
				<table class="w100">
					<tr>
					 <td>
						<table>
							<tr>
								<tr>
								<th class="condition">보고년월</th>
								<td>
									<fc:rptYm id="s_rpt_ym" name="s_rpt_ym" cssClass="AXSelect" style="width:100px;"/>
								</td>
								<th>보고조약구분</th>
								<td>
									<fc:code upperCd="GD_M_DDLG.RPT_TRTY_DSCD" id="s_rpt_trty_dscd" name="s_rpt_trty_dscd" cssClass="AXSelect" style="width:100px;"/>
								</td>
								<th>배치명</th>
								<td>
									<fc:code upperCd="BTCH_LOG.BTCH_PRGM_ID" id="s_btch_prgm_id" name="s_btch_prgm_id" cssClass="AXSelect" style="width:100px;"/>
								</td>
							</tr>
							</tr>
						</table>
					 </td>
					 <td class="middleRight">
					 	<button class="AXButton Blue" type="button" onclick="whenSubmit();return false;">
					 		<!-- 검색 -->
					 		<spring:message code='button.search' />
				 		</button>
					 </td>
					 </tr>
				 </table>
			</div>
		 </form>
		<!-- //검색영역 -->

		<!-- 단락 간격 -->
		<div class="mt40"></div>
		
		
		<!-- 그리드 영역 -->
		<div id="_GRID1" class="gridWrap" style="clear:both;"></div>
		
		
		
		<!-- //Coding Area End -->
		<!-- ############################################################ -->
	</div>
	<!-- //Content 영역 -->

	<!-- Footer 영역-->
	<%@ include file="/WEB-INF/jsp/include/common_footer.jsp" %>			
</body>
</html>