<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<%//@ include file="/WEB-INF/jsp/include/common_code.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
<script type="text/javascript">
//<![CDATA[
	/**
     * Require Files for AXISJ UI Component...
     * Based        : jQuery
     * Javascript   : AXJ.js, AXGrid.js, AXInput.js, AXSelect.js
     * CSS          : AXJ.css, AXGrid.css, AXButton.css, AXInput.css, AXSelecto.css
     */
    AXConfig.AXGrid.fitToWidthRightMargin = -1;

    var pageNo;
    var pageID = "AXGrid";
    var AXGrid_instances = [];
    var fnObj = {
        pageStart: function(){
            fnObj.grid.bind();

        },
        grid: {
            target: new AXGrid(),
            bind: function(){
                window.myGrid = fnObj.grid.target;

                var getColGroup = function(){
                    return [
							/* {key:"listgr_cd", label:"상태", width:"50", align:"center", formatter:"checkbox", display:false}, */
                            {key:"dispnum", label:"번호", width:"30", align:"center"},    						
    						{key:"empNo", label:"사번", width:"70"},
    						{key:"empNm", label:"이름", width:"70"},    						
    						{key:"brchNm", label:"지점", width:"100"},	 
    						{key:"hdpNo", label:"핸드폰", width:"70"},
    						{key:"email", label:"이메일", width:"100"},
    						{key:"fstDt", label:"가입일", width:"50", align:"center"},
	    					{
    							key:"logcnt", label:"이력보기", width:"70", align:"center",
    							formatter: function(){
    								return '<input type="button" name="lowcode" value="'+this.item.logcnt+'건" class="AXButtonSmall"/>';
    							}	    							
    						}    						
                    ];
                };
                myGrid.setConfig({
                    targetID    	: "AXGridTarget",
                    sort        	: true, //정렬을 원하지 않을 경우 (tip
                    colHeadTool 	: true, // column tool use
                    fitToWidth  	: true, // 너비에 자동 맞춤
                    colGroup    	: getColGroup(),
                    remoteSort		: false, // 서버에서 정렬을 처리(서버에서 별도 처리 필요)합니다. 헤더 클릭시 'sortBy=cost desc' 형식의 정렬 정보가 ajax 요청에 포함됩니다.
                    colHeadAlign	: "center", // 헤드의 기본 정렬 값. colHeadAlign 을 지정하면 colGroup 에서 정의한 정렬이 무시되고 colHeadAlign : false 이거나 없으면 colGroup 에서 정의한 속성이 적용됩니다.
                    height			: "650",
                    body        : {
                        onclick: function(){
                            //toast.push(Object.toJSON({ "event": "click", "index": this.index, "r": this.r, "c": this.c, "item": this.item }));
                        	$("#empNo").val(this.item.empNo);
							$("#pageNo").val(0);
							goDetail();
                        },
                        /* ondblclick 선언하면 onclick 이벤트가 0.25 초 지연 발생 됩니다. 주의 하시기 바람니다. */
                        ondblclick: function(){
                            //toast.push(Object.toJSON({ "event": "dblclick", "index": this.index, "r": this.r, "c": this.c, "item": this.item }));
                        	//onDblClickRow(this.item.listgr_cd , this.item.list_cd);
                        },
                        addClass: function(){
                        	// red, green, blue, yellow, white, gray
                            if(this.index % 2 == 0){
                                return "blue";
                            }else{
                                return "white";
                            }
                        },
                        onchangeScroll: function(){
                            //trace(this);
                            for(var i=this.startIndex;i<this.endIndex+1;i++){
                                $("#AXdate_"+i).bindDate({align:"right", valign:"top",
                                    onchange:function(){
                                        trace(this.objID);
                                        var myi = this.objID.substr(this.objID.lastIndexOf("_").number()+1);
                                        myGrid.list[myi].regDate = this.value;
                                    }
                                });
                            }
                        }
                    },
                    page: {
                    	//2016.06.16 페이징 삭제
                        display: false,
                        paging: false,
                        status:{formatter: null}
                    },
                    emptyListMSG: "<spring:message code='info.nodata.msg' />"
                });               
            },
            
            deleteItem: function(index) {
                $.Event(event).stopPropagation(); // 버튼클릭 이벤트가 row click 이벤트를 발생시키지 않도록 합니다.
                var item = myGrid.list[index];
                toast.push('deleteItem: ' + $.param(item).dec());
            },
            getExcel: function(type){
                var obj = myGrid.getExcelFormat(type);
                trace(obj);
                $("#printout").html(Object.toJSON(obj));
            },
            getSelectedItem: function(){
                trace( this.target.getSelectedItem() );
                toast.push('콘솔창에 데이터를 출력하였습니다.');
            }
        },
        emptyList: function(){
        	myGrid.setList({
				ajaxUrl:"/system/listLoginLog/list_data.do", 
				ajaxPars: {
					"empNm" 	: 	$("#searchtext").val()										
				}, 
				onLoad:function(){
					pageNo = this.page.pageNo;
				}
			});
        }
    };
    jQuery(document.body).ready(function() {
        fnObj.pageStart();
        
        //inputBox 엔터키 이벤트
        jQuery('#searchtext').keydown(function(e){        	
        	if(e.keyCode=='13'){
	        	fnObj.emptyList();
	        	return false;
        	}
        });
    });
    
	function goDetail(){		
		fnObjPop.modalOpen(FormParam($("#listForm")), '/system/listLoginLog/list_detail.do');		
	}

//]]>
</script>
<script>
	/**
	 * Require Files for AXISJ UI Component...
	 * Based		: jQuery
	 * Javascript 	: AXJ.js, AXModal.js
	 * CSS			: AXJ.css
	 */	
	var pageID = "AXModal";
	var myModal = new AXModal();
	var fnObjPop = {
		pageStart: function(){
			myModal.setConfig({
				windowID:"myModalCT", width:740,
                mediaQuery: {
                    mx:{min:0, max:767}, dx:{min:767}
                },                
				displayLoading:true,
                scrollLock: true,
				onclose: function(){
					toast.push("모달 close");
				}
			});
		},
		modalOpen: function(param, vpage){
			myModal.open({				
				url:vpage,
				pars:param.queryToObject(),
				method:"post",
				width:800,
				closeByEscKey:true
			});			
			myModal.loaded();			
			$(".windowboxFrame").css("height", 500);
		},				
		newOpen: function(){
			myModal.openNew({
				url:"/samples/AXGrid/index.html",
                pars:"a=1&b=2&c=3".queryToObject(),
				name:"mymodal_new",
				options: "width=600,height=400,resizable=yes"
			});
		}
	};
	//jQuery(document.body).ready(function(){fnObjPop.pageStart()});		
	</script>
</head>
<body>
	
	<!--gnb부분-->			
	<%@ include file="/WEB-INF/jsp/include/common_gnb.jsp" %>				
	<!--gnb부분//-->
	

	<!-- lnb 부분 -->
	<%@ include file="/WEB-INF/jsp/include/common_lnb.jsp" %>		
	<!-- //lnb 부분 -->

		<!-- /content -->
		<div class="content">
			
		<!-- /topTitle -->
		<jsp:include page="/WEB-INF/jsp/include/line_map.jsp" flush="true"/>
		<!-- //top title -->

			<!----- /Search ----->
		<form name="listForm" id="listForm" method="post" action="/system/listLoginLog/list.do">
			<!-- 링크관련 파라미터 필수로 적용 -->			
			<input type="hidden" name="empNo" id="empNo" />
			<input type="hidden" name="empNm" id="empNm" />
			<input type="hidden" name="pageNo" id="pageNo" />
			
			<!-- 링크관련 파라미터 필수로 적용 -->
			
			<div class="searchWrap">
				<table class="w100">
					<tr>
					 <td>
						<table>
							<tr>
							<th class="condition">이름</th>
							<td>
								<input type="text" name="searchtext" id="searchtext" value="" class="AXInput W200" />
							</td>
							</tr>
						</table>
					 </td>
					 <td class="middleRight">
					 	<button class="AXButton Blue" type="button" id="btn_search" onclick="fnObj.emptyList();"><spring:message code='button.search' /></button>					 						 	
					 </td>
					 </tr>
				 </table>
			</div>
		 </form>
		 <!----- //Search ----->

		<!----- /subTitle ----->
		<div class="subTitle">
			<ul>				
			</ul>
		</div>
		<!----- //subTitle ----->

		<div class="gridWrap" id="AXGridTarget"></div>
		<div id="printout"></div>		
		
	</div>
	<!-- //content -->


<!--footer부분-->
<jsp:include page="/WEB-INF//jsp/include/common_footer.jsp" flush="true"/>			
<!--footer부분//-->
</body>
</html>