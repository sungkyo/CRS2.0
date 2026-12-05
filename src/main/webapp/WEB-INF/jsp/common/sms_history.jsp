<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
<style type="text/css">
.AXGrid .AXgridScrollBody .AXGridBody .gridBodyTable tbody tr.noListTr td {
	height: auto;
}
</style>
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
                		{key:"custNm"	, label:"이름"		, width:"70" , align:"center"},
                		{key:"fstDt"	, label:"발송시간"	, width:"130", align:"center"},
                		{key:"sndMsg"	, label:"발송내용"	, width:"250", align:"left"}
                ];
            };
            myGrid.setConfig({
                targetID    	: "grid00",
                sort        	: true, //정렬을 원하지 않을 경우 (tip
                colHeadTool 	: true, // column tool use
                fitToWidth  	: true, // 너비에 자동 맞춤
                colGroup    	: getColGroup(),
                remoteSort		: false, // 서버에서 정렬을 처리(서버에서 별도 처리 필요)합니다. 헤더 클릭시 'sortBy=cost desc' 형식의 정렬 정보가 ajax 요청에 포함됩니다.
                colHeadAlign	: "center", // 헤드의 기본 정렬 값. colHeadAlign 을 지정하면 colGroup 에서 정의한 정렬이 무시되고 colHeadAlign : false 이거나 없으면 colGroup 에서 정의한 속성이 적용됩니다.
                height			: "260",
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
                	//2016.05.15 페이징처리 없앰
                	display: false,
                    paging: false,
                    status:{formatter: null}
                },
                emptyListMSG: "<spring:message code='info.nodata.msg' />"
            });
           
        },
        getSelectedItem: function(){
            trace( this.target.getSelectedItem() );
            toast.push('콘솔창에 데이터를 출력하였습니다.');
        }
    },
    emptyList: function(){
    	myGrid.setList({        		
			ajaxUrl:"/mng/common/sms_history_data.do", 
			ajaxPars: {					
				"custNo" 	: '${param.custNo}',
				"rptYm" 	: '${param.rptYm}'
			}, 
			onLoad:function(){
				pageNo = this.page.pageNo;
			}
		});
    },        
	reloadList: function(){
	    myGrid.reloadList();
	}
};
jQuery(document.body).ready(function() {
	fnObj.pageStart();
	fnObj.emptyList();
	
	$(document).on('click', '.btnClose', function(e) {
		closeModal();
	});
	
});

function closeModal() {
	parent.historyModal.close();
}

//]]>
</script>
</head>

<body>
	<!-- /popup -->
	<div class="popup">
		<div class="head">SMS발송이력</div>
		<div class="popCont">
		
			<div class="subTitle estGroup mb5" style="position:relative;">
				<ul><li class="txt">SMS 발송 이력</li></ul>
			</div>
			<div id="grid00" class="estGroup"></div>
			
			<div class="mt10 mb30" style="text-align:center;">
				<button type="button" class="AXButton DGray btnClose">닫기</button>
			</div>
			
		</div>
	</div>
	<!-- //popup -->

</body>
</html>