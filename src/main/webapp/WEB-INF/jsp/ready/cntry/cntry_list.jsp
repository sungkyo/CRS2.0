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
			
			//그리드 생성
			_GRID1 = createGrid1();
			
		});
	
		
		//그리드 생성
		function createGrid1() {
			
			//컬럼정의
			var colGroup = [
				 {key:"cntry_cd", label:"국가코드", width:"100", align:"center", display:true} 
				,{key:'cntry_nm', label:'대상국가명', width:'100',align:'center',
		       		formatter: function(){
		       			//이벤트연결
						return '<font color="blue" onclick="whenUpdate(\''+this.item.cntry_cd+'\');">'+this.item.cntry_nm+'</font>';
		       		}
				}
				,{key:'rpt_trty_dscd', label:'보고조약구분코드', width:'100', align:'center', display:false}
				,{key:'rpt_trty_dscd_nm', label:'보고조약구분', width:'100', align:'center'}
				,{key:'use_yn', label:'사용구분', width:'80', align:'center'}
				,{key:'rmk', label:'비고', width:'300', align:'left'}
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
				ajaxUrl:"/ready/cntry/listData.do", 
				ajaxPars: FormParam($("#form1")), 
				onLoad:function(){
				}
			});
			
		}
		
		//등록화면
		function whenInsert(){
			
			//파라미터추출
			var param = FormParam($("#form1"));
			
			//모달생성 및 오픈
			_MODAL1.open({				
				url:"/ready/cntry/insert.do",
				pars:param.queryToObject(),
				method:"post",
				width:600,
				closeByEscKey:true
			});		
		}
		
		//수정화면
		function whenUpdate(cntry_cd){
			
			//파라미터지정
			$("#cntry_cd").val(cntry_cd);
			
			//파라미터추출
			var param = FormParam($("#form1"));
			
			//모달생성 및 오픈
			_MODAL1.open({				
				url:"/ready/cntry/update.do",
				pars:param.queryToObject(),
				method:"post",
				width:600,
				closeByEscKey:true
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
								<th>보고조약구분</th>
								<td>
									<fc:code upperCd="GD_M_DDLG.RPT_TRTY_DSCD" id="s_rpt_trty_dscd" name="s_rpt_trty_dscd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=\"\">:: ALL ::</option>" />
								</td>
								<th>국가</th>
								<td>
									<input type="text" name="s_cntry_cd" id="s_cntry_cd" value="" class="AXInput W50" readonly/>&nbsp;
									<input type="text" name="s_cntry_nm" id="s_cntry_nm" value="" class="AXInput W100" />&nbsp;
									<a href="#" onclick="searchComCntry();return false;"><img src="/images/common/btn_search.gif"></a>&nbsp;
									<button class="AXButtonSmall Gray" type="button" onclick="deleteComCntry();">삭제</button>
								</td>
								<th>사용구분</th>
								<td>
									<select id="s_use_yn" name="s_use_yn" class="AXSelect" style="width:100px;" >
										<option value="">:: ALL ::</option>
										<option value="Y" >Y</option>
										<option value="N" >N</option>
									</select>
								</td>
							</tr>
						</table>
					 </td>
					 <td class="middleRight">
					 	<button class="AXButton Blue" type="button" onclick="whenSubmit();return false;">
					 		<!-- 검색 -->
					 		<spring:message code='button.search' />
				 		</button>
				 		<button class="AXButton Blue" type="button" onclick="whenInsert();return false;">
				 			<!-- 등록 -->
				 			<spring:message code='button.create' />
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