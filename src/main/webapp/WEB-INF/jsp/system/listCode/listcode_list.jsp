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
                            {key:"num", label:"번호", width:"40", align:"center"},
							{key:"code", label:"코드", width:"80",
					       		formatter: function(){
									//링크팝업일때 파란색              							
									return '<font color="blue" onclick="goUpdatePage(\''+this.item.code+'\');">'+this.item.code+'</font>';
					       		}
							},
							{key:"cdName", label:"코드명", width:"200" ,formatter:"string",
								formatter:function(){
									//링크팝업일때 파란색              							
									return '<font color="blue" onclick="goUpdatePage(\''+this.item.code+'\');">'+this.item.cdName+'</font>';
								}
							},		
							{key:"isuse", label:"사용여부",  width:"80", align:"center"},
							{key:"lowcode", label:"하위코드", width:"80", align:"center",
								formatter: function(){
									return '<input type="button" name="lowcode" value="하위코드"  onclick="goLowcode(\''+this.item.code+'\');" class="AXButtonSmall"/>';
								}
							},
							{
								key:"del", label:"삭제", width:"80", align:"center",
								formatter: function(){
									return '<input type="button" name="delete" value="삭제" onclick="goDelete(\''+this.item.code+'\');" class="AXButtonSmall"/>';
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
                        display: false,
                        paging: false,
                        status:{formatter: null}
                    },
                    emptyListMSG: "<spring:message code='info.nodata.msg' />"
                });
                /**
				페이지 로딩시 데이터 가져오기
				*/
				myGrid.setList({
					ajaxUrl : "/system/listCode/list_data.do",
					ajaxPars: {
						"upperCd" 	: 	$("#upperCd").val(),					
						"cdLvl" 	: 	$("#cdLvl").val(),
						"cdName" 	: 	$("#searchtext").val()						
					},
					onLoad  : function(){
						//trace(this);
					}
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
				ajaxUrl:"/system/listCode/list_data.do", 
				ajaxPars: {
					"upperCd" 	: 	$("#upperCd").val(),					
					"cdLvl" 	: 	$("#cdLvl").val(),
					"cdName" 	: 	$("#searchtext").val()
				}, 
				onLoad:function(){
				}
			});        	
        },
        getCheckedList: function(colSeq){
            var checkedList = myGrid.getCheckedList(colSeq);// colSeq
           // alert(Object.toJSON(checkedList));
            //alert(Object.toJSON(checkedList).enc());            
            //alert(JSON.stringify(checkedList));
            
            if(checkedList.length <= 0){
            	alert("데이터를 선택하세요");
            	return;
            }
            
             $.ajax({
    			url: "/system/listCode/update.do",
    			type : "post",
    			dataType : "json",
    			data : "update_data="+Object.toJSON(checkedList).enc(),
    			timeout : 10000,
    			success : function(result){				

    				if(result.resultCode == "true"){
    					//alert('a');
    					alert(result.resultMsg);
    					fnObj.emptyList();
    				}else{
    					alert(result.resultMsg);
    					//alert('b');
    				} 
    				
    			},
    			error:function(request, status, error){
    				alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
    			} 
    		});/* */
        },       
		reloadList: function(){
		    myGrid.reloadList();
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

<%--
var grid00;

$(document).ready(function() {
	grid00 = createGrid00();
	
	//inputBox 엔터키 이벤트
    jQuery('#searchtext').keydown(function(e){        	
    	if(e.keyCode=='13'){
    		loadGrid00();
        	return false;
    	}
    });
	
});

function loadGrid00() {
	var param = {upperCd:$("#upperCd").val(), cdLvl:$("#cdLvl").val(), cdName:$("#searchtext").val()};
	$.ajax({
		url: '/system/listCode/list_data.do'
		, type: 'post'
		, data: param
		, success: function(data) {
			grid00.setList(data.list);
		}
	});
}

function createGrid00() {
	var colGroup = [
		{key:"num", label:"번호", width:"40", align:"center"},
		{key:"code", label:"코드", width:"80",
       		formatter: function(){
				//링크팝업일때 파란색              							
				return '<font color="blue" onclick="goUpdatePage(\''+this.item.code+'\');">'+this.item.code+'</font>';
       		}
		},
		{key:"cdName", label:"코드명", width:"200" ,formatter:"string",
			formatter:function(){
				//링크팝업일때 파란색              							
				return '<font color="blue" onclick="goUpdatePage(\''+this.item.code+'\');">'+this.item.cdName+'</font>';
			}
		},		
		{key:"isuse", label:"사용여부",  width:"80", align:"center"},
		{key:"lowcode", label:"하위코드", width:"80", align:"center",
			formatter: function(){
				return '<input type="button" name="lowcode" value="하위코드"  onclick="goLowcode(\''+this.item.code+'\');" class="AXButtonSmall"/>';
			}
		},
		{
			key:"del", label:"삭제", width:"80", align:"center",
			formatter: function(){
				return '<input type="button" name="delete" value="삭제" onclick="goDelete(\''+this.item.code+'\');" class="AXButtonSmall"/>';
			}
		}
	];
	
	var axConfig = {
		targetID: 'AXGridTarget'
		, colGroup: colGroup		
	};
	var grid = createGrid(axConfig);
	return grid;
}
--%>

function goDelete(code){
	if(!confirm("<spring:message code='common.delete.msg' />")){
		return false;
	}		
	
	$("#code").val(code);
	
	$.ajax({
		url: "<c:url value='/system/listCode/delete.do'/>",
		type : "post",
		dataType : "json",
		data : $("#listForm").serialize(),
		timeout : 10000,
		success : function(result){
			
			if(result.resultCode == "true"){
				alert(result.resultMsg);
				fnObj.emptyList();
			}else{
				alert(result.resultMsg);
			}
			
		},
		error:function(request, status, error){
			alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
		}
	});
}

//수정화면
function goUpdatePage(code){
	$("#code").val(code);
	$("#upperCd").val("000000");
	$("#cdLvl").val("0");
	fnObjPop.modalOpen(FormParam($("#listForm")), '/system/listCode/update_page.do');	
}

// 하위코드 리스트
function goLowcode(code){
	$("#upperCd").val(code);
	$("#cdLvl").val(Number($("#cdLvl").val())+1);
	fnObjPop.modalOpen2(FormParam($("#listForm")), '/system/listCode/sub_list.do');	
	$("#upperCd").val("000000");
	$("#cdLvl").val("0");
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
				width:400,
				closeByEscKey:true
			});			
			myModal.loaded();			
			$(".windowboxFrame").css("height", 200);
		},		
		modalOpen2: function(param, vpage){			
			myModal.open({				
				url:vpage,
				pars:param.queryToObject(),
				method:"post",
				width:1000,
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
		<form name="listForm" id="listForm" method="post" action="/system/listCode/list.do">
			<!-- 링크관련 파라미터 필수로 적용 -->
			<input type="hidden" name="upperCd" id="upperCd" value="000000"/>			
			<input type="hidden" name="cdLvl" id="cdLvl" value="0"/>			
			
			<input type="hidden" name="cdName" id="cdName" value="${param.cdName}"/>
			<input type="hidden" name="code" id="code" value="${param.code}"/>
			
			<!-- 링크관련 파라미터 필수로 적용 -->
			
			<div class="searchWrap">
				<table class="w100">
					<tr>
					 <td>
						<table>
							<tr>
							<th class="condition">코드명</th>
							<td>
								<input type="text" name="searchtext" id="searchtext" value="" class="AXInput W200" />
							</td>
							</tr>
						</table>
					 </td>
					 <td class="middleRight">
					 	<button class="AXButton Blue" type="button" id="btn_search" onclick="fnObj.emptyList();"><spring:message code='button.search' /></button>
					 	<button class="AXButton Blue" type="button" id="btn_create"  onclick="fnObjPop.modalOpen(FormParam(this.form), '/system/listCode/insert_page.do');"><spring:message code='button.create' /></button>
<%-- 					 	<button class="AXButton Sky" type="button" id="btn_save" onclick="myGridSave();"><spring:message code='button.save' /></button>					 	 --%>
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