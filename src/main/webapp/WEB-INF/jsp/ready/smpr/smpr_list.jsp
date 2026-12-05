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
		var _GRID2 = null;
		var _MODAL1 = new AXModal();
		
	
		//JQuery Ready
		$(document).ready(function() {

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
			
			//그리드생성
			_GRID2 = createGrid2();
			
			//엔터키 처리
			$("#s_gd_nam").on('keydown', function(e) {
				if (e.keyCode == 13) {
					whenSmprSearch(1, "Y");
				}
			});
			
		});
	
		
		//그리드 생성
		function createGrid1() {
			
			var dis_person = true;
			var dis_comp = false;
			if($("#s_tab_cust_knd").val() == "COMP"){
				dis_person = false;
				dis_comp = true;
			}
			
			//컬럼정의
			var colGroup = [
				 {key:'status', width:'30', align:'center', formatter:"checkbox", formatterLabel:""}
				,{key:"sno", label:"순번", width:"40", align:"center", display:true} 
				,{key:"snp", label:"일련번호", width:"40", align:"center", display:false} 
				,{key:'aprv_yn', label:"승인여부", width:"70", align:"center"}
				,{key:'aprv_empnm', label:'승인자', width:'80', align:'center'}
				
				,{key:"mg_brch_nm", label:"처리지점", width:"80", align:"center"} 
				,{key:'bs_cust_no', label:'대표고객번호', width:'90', align:'center'}
				,{key:'bs_cust_nm', label:'대표고객명', width:'100', align:'center'}
				,{key:'act', label:'정보등록', width:'90', align:'center',
		      		formatter: function(){
						if(this.item.aprv_yn=='Y'){
							return "<button type='button' class='AXButtonSmall Sky' disabled>정보등록</button>";
						}else{
							return "<button type='button' onclick='updateInfo(\""+ this.item.snp +"\", \""+ this.item.cust_no +"\");return false;' class='AXButtonSmall Sky'>정보등록</button>";
						}					
					}	
				}
				,{key:"cust_no", label:"고객번호", width:"100", align:"center", display:false} 
				,{key:"cust_nm", label:"고객명", width:"100", align:"left"} 
				,{key:'birth_dt', label:'생년월일', width:'100', align:'center', display:dis_person}
				,{key:'cp_no', label:'법인등록번호', width:'100', align:'center', display:dis_comp}
				,{key:'home_addr', label:'주소', width:'150', align:'center'}
				,{key:"fst_nm", label:"등록자", width:"100", align:"center"} 
				,{key:'fst_dt_nm', label:'등록일', width:'150', align:'center'}
				,{key:'rmk', label:'비고', width:'150', align:'left'}
			];
			
			//그리드 속성설정
			var axConfig = {
				targetID: '_GRID1'		//그리드을 생성할 element id 지정
				, colGroup: colGroup	//컬럼정의
                , colHeadTool: true 	//컬럼 tool 사용여부
                , sort: true 			//컬럼 정렬여부
                , fitToWidth: true 		//너비에 자동 맞춤
				, height: '200'			//높이지정
			};
			
			//그리드 생성
			var grid = createGrid(axConfig);
			return grid;
		}

		//그리드 생성
		function createGrid2() {
			
			var dis_person = true;
			var dis_comp = false;
			if($("#s_tab_cust_knd").val() == "COMP"){
				dis_person = false;
				dis_comp = true;
			}
			
			//컬럼정의
			var colGroup = [
				 {key:'status', width:'30', align:'center', formatter:"checkbox", formatterLabel:""}
				,{key:"sno", label:"순번", width:"40", align:"center"} 
				,{key:"mg_brch_nm", label:"관리지점", width:"80", align:"center"} 
				,{key:"cust_no", label:"고객번호", width:"100", align:"center", display:false}
				,{key:"cust_nm", label:"고객명", width:"120", align:"left"} 
				,{key:'birth_dt', label:'생년월일', width:'100', align:'center'}
				,{key:'mblt_no', label:'핸드폰번호', width:'100', align:'center'}
				,{key:'zpcd', label:'우편번호', width:'100', align:'center', display:dis_person}
				,{key:'home_addr', label:'주소', width:'150', align:'center'}
				,{key:'cp_no', label:'법인등록번호', width:'100', align:'center', display:dis_comp}
				,{key:"cntry_cd_nm", label:"국가명", width:"100", align:"center"} 
				,{key:'cntry_cd', label:'국적코드', width:'100', align:'center'}
				,{key:'cntry_knd_nm', label:'외국인구분코드', width:'100', align:'center'}
			];
			
			//그리드 속성설정
			var axConfig = {
				targetID: '_GRID2'		//그리드을 생성할 element id 지정
				, colGroup: colGroup	//컬럼정의
                , colHeadTool: true 	//컬럼 tool 사용여부
                , sort: true 			//컬럼 정렬여부
                , fitToWidth: true 		//너비에 자동 맞춤
				, height: '300'			//높이지정
				, page: {				//페이지 정의(페이지 미사용시 삭제)
					display: true,
					paging: true,
					status:{formatter: null},
					onchange: function (pageNum){
						//그리드 페이징 처리
						whenSmprSearch(pageNum, "N");
					}
				}
			};
			
			//그리드 생성
			var grid = createGrid(axConfig);
			return grid;
		}
		
		//동일인 정보 로드
		function whenSubmit(){
			
			//그리드 데이타 로드
			_GRID1.setList({        		
				ajaxUrl:"/ready/smpr/listData.do", 
				ajaxPars: FormParam($("#form1")), 
				onLoad:function(){
				}
			});
		}
	
	
		//추정정보 로드
		function whenSmprSearch(pageNum, smpr_yn){
			
			//페이지지정 (페이지 미사용시 생략가능)
			_GRID2.page.pageNo = pageNum; 	//생략가능 (Default : 1) 
			_GRID2.page.pageSize = 20;		//생략가능 (Default : 20) 
			$("#pageNum").val(pageNum);
			
			//그리드 데이타 로드
			_GRID2.setList({        		
				ajaxUrl:"/ready/smpr/asm/listData.do", 
				ajaxPars: FormParam($("#form1")), 
				onLoad:function(){
					if(smpr_yn == "Y"){
						whenSubmit();	
					}
					//console.log("Data Load");
				}
			});
		}
	
		
		//동일인기본 등록
		function addSmpr(){
			
			var row_cnt = _GRID2.getCheckedList(0).length;
			if(row_cnt < 1){
				alert("등록 대상이 없습니다!");
				return;
			}
			
			if(confirm("동일인으로 등록 하시겠습니까?")){

				//한글전달 위해 인코딩(필수)
				var update_data = Object.toJSON(_GRID2.getCheckedList(0)).enc();
				$("#update_data").val(update_data);
				
				//데이타 저장
				$("#form1").ajaxForm({
	            	type:"post",
	            	url:"/ready/smpr/insertExecute.do",
	            	async: false,
	                dataType: 'JSON',
	            	success: function(result){				
	
	    				if(result.resultCode == "true"){
	    					//성공
	    					alert(result.resultMsg);
	    					$("#update_data").val("");
	    					
	    					//데이터 재로드
	    					whenSmprSearch(1, "Y");
	    				}else{
	    					//실패
	    					alert(result.resultMsg);
	    				}
	            	}
	            });
	            $("#form1").submit();
			}
		}
		
		
		//승인상태 수정
		function whenUpdate(aprv_yn){

			var row_cnt = _GRID1.getCheckedList(0).length;
			if(row_cnt < 1){
				alert("선택 대상이 없습니다!");
				return;
			}
			
			if(confirm("저장 하시겠습니까?")){

				$("#aprv_yn").val(aprv_yn);
				
				//한글전달 위해 인코딩(필수)
				var update_data = Object.toJSON(_GRID1.getCheckedList(0)).enc();
				$("#update_data").val(update_data);
				
				
				//데이타 저장
				$("#form1").ajaxForm({
	            	type:"post",
	            	url:"/ready/smpr/updateExecute.do",
	            	async: false,
	                dataType: 'JSON',
	            	success: function(result){				
	
	    				if(result.resultCode == "true"){
	    					//성공
	    					alert(result.resultMsg);
	    					$("#update_data").val("");
	    					
	    					//데이터 재로드
	    					whenSubmit();
	    				}else{
	    					//실패
	    					alert(result.resultMsg);
	    				}
	            	}
	            });
	            $("#form1").submit();
			}
			
			
		}
		
		//대표고객 지정
		function updateInfo(snp, cust_no){
			
			//파라미터 저장			
			$("#snp").val(snp);
			$("#cust_no").val(cust_no);
			
			//파라미터추출
			var param = FormParam($("#form1"));
			
			//모달생성 및 오픈
			_MODAL1.open({				
				url:"/ready/smpr/bscust/update.do",
				pars:param.queryToObject(),
				method:"post",
				width:500,
				closeByEscKey:true
			});
		}
		
		//동일인 추가
		function whenInsert(){
			
			//파라미터추출
			var param = FormParam($("#form1"));
			
			//모달생성 및 오픈
			_MODAL1.open({				
				url:"/ready/smpr/insert.do",
				pars:param.queryToObject(),
				method:"post",
				width:700,
				closeByEscKey:true
			});
		}
		
		

		
		//탭변경
		function changeTab(idx){
			//탭 구분값 
			$("#s_tab_cust_knd").val(idx);
			
			//폼초기화
			$("#s_mg_brch_cd").val("");
			$("#s_cust_no").val("");
			$("#s_cust_nm").val("");
			$("#s_aprv_yn").val("");
			$("#update_data").val("");
			$("#aprv_yn").val("");
			$("#snp").val("");
			$("#cust_no").val("");
			
			$("#form1").attr({
				action:"/ready/smpr/list.do",				
				method:"post",				
				target:"_self"				
			});
			$("#form1").submit();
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
		<form name="form1" id="form1" method="post" action="/ready/smpr/list.do">
			<input type="hidden" name="pageNum" id="pageNum" value="${rmap.param.pageNum }" />
			<input type="hidden" name="s_tab_cust_knd" id="s_tab_cust_knd" value="${rmap.param.s_tab_cust_knd }" />
			<input type="hidden" name="update_data" id="update_data" value="" />
			<input type="hidden" name="aprv_yn" id="aprv_yn" value="" />
			<input type="hidden" name="snp" id="snp" value="" />
			<input type="hidden" name="cust_no" id="cust_no" value="" />
			
			<div class="searchWrap">
				<table class="w100">
					<tr>
						 <td>
							<table>
								<tr>
									<th>관리지점</th>
									<td>
										<fc:brch id="s_mg_brch_cd" name="s_mg_brch_cd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
									</td>
									<th>고객조회</th>
									<td>
										<input type="text" name="s_cust_no" id="s_cust_no" value="" class="AXInput W50" title="고객번호" hidden="true" />&nbsp;
										<input type="text" name="s_cust_nm" id="s_cust_nm" value="" class="AXInput W100" title="고객명" />&nbsp;
										<input type="text" name="s_ac_no" 	id="s_ac_no"   value="" title="계좌번호" hidden="true" />
										<a href="#" onclick="searchTargetCust();return false;"><img src="/images/common/btn_search.gif"></a>&nbsp;
										<button class="AXButtonSmall Gray" type="button" onclick="deleteTargetCust();">삭제</button>
									</td>	
									<th>승인여부</th>
									<td >
										<select id="s_aprv_yn" name="s_aprv_yn" class="AXSelect" style="width:100px;"  >
											<option value="">:: ALL ::</option>
											<option value="Y" >Y</option>
											<option value="N" >N</option>
										</select>
									</td>
								</tr>
							</table>
						 </td>
						 <td class="middleRight">
						 	<button class="AXButton Blue" type="button" onclick="whenSmprSearch(1, 'Y');return false;">검색</button>
							<button class="AXButton Blue" type="button" onclick="whenInsert();return false;">동일인등록</button>
						 </td>
					 </tr>
				 </table>
			</div>
		 </form>
		<!-- //검색영역 -->

		<!-- 버튼영역 -->
		 <div>
			<div style="float:right; margin:10px 0 10px 0;">
				<button class="AXButton Blue" type="button" onclick="whenUpdate('Y');return false;">승인</button>
				<button class="AXButton Blue" type="button" onclick="whenUpdate('N');return false;">해제</button>
				<button class="AXButton Red" type="button" onclick="whenUpdate('D');return false;">삭제</button>
			</div>
		</div>
		
		<!-- 동일인 정보 -->
		<div class="subTitle">
			<ul><li class="txt">동일인 정보</li></ul>
		</div>
		
		<!-- 탭 영역 -->
		<div  style="clear:both;"></div>
		<div class="subTab" style="position:relative;">
			<ul class="tabMenu">
				<li id="tab1" style="min-width:80px; text-align:center;" class="${rmap.param.s_tab_cust_knd eq 'PERSON' ? 'selected' : '' }"><a href="#" onclick="changeTab('PERSON'); return false;">개인</a></li>
				<li id="tab2" style="min-width:80px; text-align:center;" class="${rmap.param.s_tab_cust_knd eq 'COMP' ? 'selected' : '' }"><a href="#" onclick="changeTab('COMP'); return false;">기업</a></li>				
			</ul>			
		</div>

		<!-- 그리드 영역 -->
		<div id="_GRID1" class="gridWrap" style="clear:both;"></div>
		
		
		<!-- 버튼영역 -->
		 <div style="text-align: center;">
			<div style="float: center; margin:10px;">
				<button class="AXButton Sky" type="button" onclick="addSmpr();return false;">  ▲  </button>
			</div>
		</div>
		
		<!-- 동일인 추정 정보 -->
		<div class="subTitle">
			<ul><li class="txt">동일인 추정 정보</li></ul>
		</div>
		
		<!-- 그리드 영역 -->
		<div  style="clear:both;"></div>
		<div id="_GRID2" class="gridWrap" style="clear:both;"></div>
		
		
		<!-- //Coding Area End -->
		<!-- ############################################################ -->
	</div>
	<!-- //Content 영역 -->

	<!-- Footer 영역-->
	<%@ include file="/WEB-INF/jsp/include/common_footer.jsp" %>			
</body>
</html>