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
			

			//숫자만 입력
	    	$("#s_cust_no").on("keyup keydown", function(e) {
	    		var s_cust_no = ($(this).val()).replace(/[^0-9]/gi, "").left(15);
	    		$(this).val(s_cust_no);
	    	});
			//고객조회
			$("#s_cust_no, #s_cust_nm").on('keydown', function(e) {
				if (e.keyCode == 13) {
					searchTargetCust();
				}
			});
			
			//그리드생성
			_GRID1 = createGrid1();
			
		});
	
		
		//그리드 생성
		function createGrid1() {
			
			//컬럼정의
			var colGroup = [
				 {key:"status", label:"no", width:"30", align:"center", formatter:"checkbox", formatterLabel:""} 
				,{key:'id', label:'아이디', width:'100',align:'center',
		       		formatter: function(){
		       			//이벤트연결
						return '<font color="blue" onclick="whenUpdate(\''+this.item.id+'\');">'+this.item.id+'</font>';
		       		}
				}
				,{key:'name', label:'이름', width:'100', align:'center'}
				,{key:'age', label:'나이', width:'80', align:'center'}
				,{key:'reg_id', label:'등록자', width:'100', align:'center'}
				,{key:'reg_dt', label:'등록일', width:'200', align:'center'}
			];
			
			//그리드 속성설정
			var axConfig = {
				targetID: '_GRID1'		//그리드을 생성할 element id 지정
				, colGroup: colGroup	//컬럼정의
                , colHeadTool: true 	//컬럼 tool 사용여부
                , sort: true 			//컬럼 정렬여부
                , fitToWidth: true 		//너비에 자동 맞춤
				, height: '600'			//높이지정
				, page: {				//페이지 정의(페이지 미사용시 삭제)
					display: true,
					paging: true,
					status:{formatter: null},
					onchange: function (pageNum){
						//그리드 페이징 처리
						//console.log("page.onchange", pageNum);
						whenSubmit(pageNum);
					}
				}
				, body: {
					//이벤트 핸들러 정의
					onclick: function(e) {
						//console.log("onclick!", e);
					},
					ondblclick: function(e){
						//console.log("ondblclick!", e);
                    }
				}
			};
			
			//그리드 생성
			var grid = createGrid(axConfig);
			return grid;
		}

	
		//조회
		function whenSubmit(pageNum){
			
			//페이지지정 (페이지 미사용시 생략가능)
			_GRID1.page.pageNo = pageNum; 	//생략가능 (Default : 1) 
			_GRID1.page.pageSize = 20;		//생략가능 (Default : 20) 
			$("#pageNum").val(pageNum);
			
			//그리드 데이타 로드
			_GRID1.setList({        		
				ajaxUrl:"/samples/listData.do", 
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
				url:"/samples/insert.do",
				pars:param.queryToObject(),
				method:"post",
				width:400,
				closeByEscKey:true
			});		
		}
		
		//수정화면
		function whenUpdate(id){
			
			//파라미터지정
			$("#id").val(id);
			
			//파라미터추출
			var param = FormParam($("#form1"));
			
			//모달생성 및 오픈
			_MODAL1.open({				
				url:"/samples/update.do",
				pars:param.queryToObject(),
				method:"post",
				width:400,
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
		<form name="form1" id="form1" method="post" action="/samples/list.do">
			<input type="hidden" name="pageNum" id="pageNum" value="" />
			<input type="hidden" name="id" id="id" value="" />
			
			
			<div class="searchWrap">
				<table class="w100">
					<tr>
						<td>
							<table>
								<colgroup><col width="100px" /><col/><col width="100px" /><col/><col width="100px" /><col/></colgroup>
								<tr>
									<th class="condition">보고년월</th>
									<td>
										<fc:rptYm id="rpt_Ym" name="rpt_Ym" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
									</td>
									<th class="condition">보고조약구분</th>
									<td>
										<fc:code upperCd="GD_M_DDLG.RPT_TRTY_DSCD" id="s_rpt_trty_dscd" name="s_rpt_trty_dscd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
									</td>
									<th>국가</th>
									<td>
										<input type="text" name="s_cntry_cd" id="s_cntry_cd" value="" class="AXInput W50" readonly/>&nbsp;
										<input type="text" name="s_cntry_nm" id="s_cntry_nm" value="" class="AXInput W100" />&nbsp;
										<!-- 
										윈도우 팝업의 경우 파라미터 'Y' 전달										
										<a href="#" onclick="searchComCntry('Y');return false;"><img src="/images/common/btn_search.gif"></a> 
										-->
										<a href="#" onclick="searchComCntry();return false;"><img src="/images/common/btn_search.gif"></a>&nbsp;
										<button class="AXButtonSmall Gray" type="button" onclick="deleteComCntry();">삭제</button>
									</td>
								</tr>
								<tr>
									<th>관리지점</th>
									<td>
										<fc:brch id="s_brch_cd" name="s_brch_cd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
									</td>	
									<th>고객구분</th>
									<td>
										<fc:code upperCd="701" id="s_cust_kind" name="s_cust_kind" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
									</td>
									<th>신규여부</th>
									<td>
										<fc:code upperCd="707" id="s_nw_prx_yn" name="s_nw_prx_yn" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
									</td>	
								</tr>
								<tr>
									<th>고객번호</th>
									<td>
										<input type="text" name="s_cust_no" id="s_cust_no1" value="" class="AXInput W90 search" />
									</td>									
									<th>고객명</th>
									<td>
										<input type="text" name="s_cust_nm" id="s_cust_nm1" value="" class="AXInput W150 search" />
									</td>
									
									
									<th>고객조회</th>
									<td>
										<input type="text" name="s_cust_no" id="s_cust_no" value="" class="AXInput W50" title="고객번호" />&nbsp;
										<input type="text" name="s_cust_nm" id="s_cust_nm" value="" class="AXInput W100" title="고객명" />&nbsp;
										<a href="#" onclick="searchTargetCust();return false;"><img src="/images/common/btn_search.gif"></a>&nbsp;
										<button class="AXButtonSmall Gray" type="button" onclick="deleteTargetCust();">삭제</button>
									</td>
								</tr>
							</table>
					 	</td>
					 	<td class="middleRight">
					 		<button class="AXButton Blue" type="button" onclick="whenSubmit(1);return false;">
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


		<!-- 버튼영역 -->
		 <div>
			<div style="float:right; margin:10px 0 10px 0;">
		 		<button class="AXButton Blue" type="button">버튼명</button>
				<button class="AXButton Sky" type="button" >예외법인생성 배치실행</button>
			</div>
		</div>
		
		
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