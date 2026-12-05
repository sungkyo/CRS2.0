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
				 {key:'rpt_trty_dscd', label:'보고조약구분코드', width:'100', align:'center', display:false}
				,{key:"rpt_ym", label:"보고년월코드", width:"100", align:"center", display:false} 
				,{key:'rpt_trty_dscd_nm', label:'보고조약구분', width:'100', align:'center',
					formatter: function(){
		       			//이벤트연결
						return '<font color="black" onclick="whenUpdate(\''+this.item.rpt_trty_dscd+'\', \''+this.item.rpt_ym+'\');">'+this.item.rpt_trty_dscd_nm+'</font>';
		       		}
				}
				,{key:"rpt_ym_nm", label:"보고년월", width:"100", align:"center",
		       		formatter: function(){
		       			//이벤트연결
						return '<font color="black" onclick="whenUpdate(\''+this.item.rpt_trty_dscd+'\', \''+this.item.rpt_ym+'\');">'+this.item.rpt_ym_nm+'</font>';
		       		}
				} 
				,{key:'rmnd_bs_dt_nm', label:'잔액기준일', width:'100', align:'center',
					formatter: function(){
		       			//이벤트연결
						return '<font color="black" onclick="whenUpdate(\''+this.item.rpt_trty_dscd+'\', \''+this.item.rpt_ym+'\');">'+this.item.rmnd_bs_dt_nm+'</font>';
		       		}
				}
				,{key:'rpt_cplt_dt_nm', label:'보고완료', width:'120', align:'center',
					formatter: function(){
		       			//이벤트연결
						return '<font color="black" onclick="whenUpdate(\''+this.item.rpt_trty_dscd+'\', \''+this.item.rpt_ym+'\');">'+this.item.rpt_cplt_dt_nm+'</font>';
		       		}
				}
				,{key:'ddlg_st_dt_nm', label:'실사시작일', width:'120', align:'center',
					formatter: function(){
		       			//이벤트연결
						return '<font color="black" onclick="whenUpdate(\''+this.item.rpt_trty_dscd+'\', \''+this.item.rpt_ym+'\');">'+this.item.ddlg_st_dt_nm+'</font>';
		       		}
				}
				,{key:'ddlg_nd_dt_nm', label:'실사종료일', width:'120', align:'center',
					formatter: function(){
		       			//이벤트연결
						return '<font color="black" onclick="whenUpdate(\''+this.item.rpt_trty_dscd+'\', \''+this.item.rpt_ym+'\');">'+this.item.ddlg_nd_dt_nm+'</font>';
		       		}
				}
				,{key:'crcd', label:'환율코드', width:'100', align:'center',
					formatter: function(){
		       			//이벤트연결
						return '<font color="black" onclick="whenUpdate(\''+this.item.rpt_trty_dscd+'\', \''+this.item.rpt_ym+'\');">'+this.item.crcd+'</font>';
		       		}	
				}
				,{key:'bs_exrt_nm', label:'기준환율', width:'100', align:'right',
					formatter: function(){
		       			//이벤트연결
						return '<font color="black" onclick="whenUpdate(\''+this.item.rpt_trty_dscd+'\', \''+this.item.rpt_ym+'\');">'+this.item.bs_exrt_nm+'</font>';
		       		}	
				}
				,{key:'bndl_ddlg_yn', label:'일괄실사여부', width:'120', align:'center', display:false,
					formatter: function(){
		       			//이벤트연결
						return '<font color="black" onclick="whenUpdate(\''+this.item.rpt_trty_dscd+'\', \''+this.item.rpt_ym+'\');">'+this.item.bndl_ddlg_yn+'</font>';
		       		}	
				}
				/* ,{key:'rprt_clsn_yn', label:'보고서생성마감여부', width:'140', align:'center',
					formatter: function(){
		       			//이벤트연결
						return '<font color="black" onclick="whenUpdate(\''+this.item.rpt_trty_dscd+'\', \''+this.item.rpt_ym+'\');">'+this.item.rprt_clsn_yn+'</font>';
		       		}	
				} */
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
				ajaxUrl:"/ready/base/listData.do", 
				ajaxPars: FormParam($("#form1")), 
				onLoad:function(){
					//console.log("Data Load");
				}
			});
			
		}
		
		//등록화면
		function whenInsert(){
			
			//파라미터추출
			var param = FormParam($("#form1"));
			
			//모달생성 및 오픈
			_MODAL1.open({				
				url:"/ready/base/insert.do",
				pars:param.queryToObject(),
				method:"post",
				width:800,
				closeByEscKey:true
			});		
		}
		
		//수정화면
		function whenUpdate(rpt_trty_dscd, rpt_ym){
			
			//파라미터지정
			$("#rpt_trty_dscd").val(rpt_trty_dscd);
			$("#rpt_ym").val(rpt_ym);
			
			//파라미터추출
			var param = FormParam($("#form1"));
			
			//모달생성 및 오픈
			_MODAL1.open({				
				url:"/ready/base/update.do",
				pars:param.queryToObject(),
				method:"post",
				width:800,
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
		<form name="form1" id="form1" method="post" action="/ready/base/list.do">
			<input type="hidden" name="rpt_trty_dscd" id="rpt_trty_dscd" value="" />
			<input type="hidden" name="rpt_ym" id="rpt_ym" value="" />
			
			
			<div class="searchWrap">
				<table class="w100">
					<tr>
					 <td>
						<table>
							<tr>
								<th>보고년월</th>
								<td>
									<fc:rptYm id="s_rpt_ym" name="s_rpt_ym" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
								</td>
								<th>보고조약구분</th>
								<td>
									<fc:code upperCd="GD_M_DDLG.RPT_TRTY_DSCD" id="s_rpt_trty_dscd" name="s_rpt_trty_dscd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=\"\">:: ALL ::</option>" />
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