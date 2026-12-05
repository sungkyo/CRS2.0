<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common_samples.jsp" %>
<!DOCTYPE html>
<html>
<head>
	<title><%=sulutionOwnerName%> FATCA</title>
	<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">  
	<meta http-equiv="X-UA-Compatible" content="IE=Edge">
	<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>

    <script id="jscode">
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
                        {key:"no",    label:"번호", width:"50", align:"right"},
                        {key:"btns",  label:"삭제", width:"40", align:"center", formatter: function(){
                            return '<button type="button" name="delete" onclick="fnObj.grid.deleteItem(' + this.index + ');"><i class="axi axi-trash-o"></i></button>';
                        }},
                        {key:"title", label:"제목", width:"200",
                            tooltip:function() {
                                return this.item.no + "." + this.item.title + "/" + this.key + "/" + this.value;
                            },
                            colHeadTool: false,
                            sort: false
                        },
                        {key:"writer",  label:"작성자", width:"100"},
                        {key:"regDate", label:"작성일", width:"100"},
                        {key:"price",   label:"가격",   width:"100", align:"right", formatter:"money"},
                        {key:"amount",  label:"수량",   width:"80",  align:"right", formatter:"money"},
                        {key:"cost",    label:"금액",   width:"100", align:"right",
                            formatter:function(){
                                return (this.item.price.number() * this.item.amount.number()).money();
                            }
                        },
                        {key:"desc", label:"비고", width:"200", formatter: function(){
	                        return this.index;

                        }}
                    ];
                };

                myGrid.setConfig({
                    targetID    : "AXGridTarget",
                    sort        : true, //정렬을 원하지 않을 경우 (tip
                    colHeadTool : true, // column tool use
                    fitToWidth  : true, // 너비에 자동 맞춤
                    colGroup    : getColGroup(),
                    colHeadAlign: "center", // 헤드의 기본 정렬 값. colHeadAlign 을 지정하면 colGroup 에서 정의한 정렬이 무시되고 colHeadAlign : false 이거나 없으면 colGroup 에서 정의한 속성이 적용됩니다.
                    body        : {
                        onclick: function(){
                            toast.push(Object.toJSON({ "event": "click", "index": this.index, "r": this.r, "c": this.c, "item": this.item }));
                            // this.list, this.page
                        },
                        /* ondblclick 선언하면 onclick 이벤트가 0.25 초 지연 발생 됩니다. 주의 하시기 바람니다. */
                        ondblclick: function(){
                            toast.push(Object.toJSON({ "event": "dblclick", "index": this.index, "r": this.r, "c": this.c, "item": this.item }));
                            // this.list, this.page
                        },
                        addClass: function(){
                            return (this.index % 2 == 0 ? "gray" : "white"); // red, green, blue, yellow, white, gray
                        }
                    },
                    page: {
                        display: false,
                        paging: false
                    }
                });

                var list = [
                    {no:1, title:"AXGrid 첫번째 줄 입니다.", writer:"김기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:1709401, amount:10}, // item
                    {no:2, title:"AXGrid 두번째 줄 입니다.", writer:"정기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:12300.00, amount:7},
                    {no:3, title:"AXGrid 세번째 줄 입니다.", writer:"한기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:12000, amount:5},
                    {no:4, title:"AXGrid 세번째 줄 입니다.", writer:"박기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:13000, amount:4},
                    {no:5, title:"AXGrid 세번째 줄 입니다.", writer:"곽기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:3000, amount:3},
                    {no:6, title:"AXGrid 세번째 줄 입니다.", writer:"문기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:123000, amount:2},
                    {no:7, title:"AXGrid 세번째 줄 입니다.", writer:"소기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:129500, amount:1},
                    {no:8, title:"AXGrid 첫번째 줄 입니다.", writer:"재기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:123000, amount:10}//,
		                /*
                    {no:9, title:"AXGrid 두번째 줄 입니다.", writer:"원기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:12300, amount:7},
                    {no:10, title:"AXGrid 세번째 줄 입니다.", writer:"고기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:12000, amount:5},
                    {no:11, title:"AXGrid 세번째 줄 입니다.", writer:"장기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:13000, amount:4},
                    {no:12, title:"AXGrid 세번째 줄 입니다.", writer:"장기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:3000, amount:3},
                    {no:13, title:"AXGrid 세번째 줄 입니다.", writer:"장기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:123000, amount:2},
                    {no:14, title:"AXGrid 세번째 줄 입니다.", writer:"장기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:129500, amount:1},
                    {no:15, title:"AXGrid 두번째 줄 입니다.", writer:"장기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:12300, amount:7},
                    {no:16, title:"AXGrid 세번째 줄 입니다.", writer:"장기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:12000, amount:5},
                    {no:17, title:"AXGrid 세번째 줄 입니다.", writer:"장기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:13000, amount:4},
                    {no:18, title:"AXGrid 세번째 줄 입니다.", writer:"장기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:3000, amount:3},
                    {no:19, title:"AXGrid 세번째 줄 입니다.", writer:"장기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:123000, amount:2},
                    {no:20, title:"AXGrid 세번째 줄 입니다.", writer:"장기영", regDate:"2013-01-18", desc:"myGrid.setList 의 첫번째 사용법 list json 직접 지정 법", price:129500, amount:1}
                    */
                ];
                myGrid.setList(list);
                //trace(myGrid.getSortParam());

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
        }
    };
    jQuery(document.body).ready(function() {
        fnObj.pageStart();
    });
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
	var fnObjp = {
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
		modalOpen: function(){
			myModal.open({
				url:"/mng/menu/test1.do",
				//url:"/samples/AXUpload5/index.php",
				pars:"a=1&b=2&c=3".queryToObject(),
				top:100,
				closeByEscKey:true
			});
		},
		modalOpenDiv: function(){
			myModal.openDiv({
				modalID:"modalDiv01",
				targetID:"modalContent",
				width:300,
				top:100
			});
		},
		modalOpenDiv2: function(){
			myModal.openDiv({
				modalID:"modalDiv02",
				targetID:"modalContent2",
				width:300,
				top:100,
				closeByEscKey:true
			});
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
	jQuery(document.body).ready(function(){fnObjp.pageStart()});
	</script>
</head>

<body>
<%--
<a href="javascript:toggleD(revisionlink)" class="favMenu">메뉴</a>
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
--%>
<!-- /Header -->
<%@ include file="/WEB-INF/jsp/include/common_gnb.jsp" %>
<!-- //END Header -->

<!-- /container -->
<div id="mainContent">
	<!--
	<ul>
		<li>
			<div class="private">
				<p></p>
				<ul>
					<li><strong>홍길동</strong>님 / <small>d1234567</small></li>
					<li class="mt7">전산정보부(운영)</li>
				</ul>
			</div>
		</li>
		<li>
			<div class="sign">
				<div class="inner"></div>
				<span class="tit">CTR<br />(미처리)</span>
				<span class="gun"><em>0</em>건</span>
			</div>
		</li>
		<li>
			<div class="sign on">
				<div class="inner"></div>
				<span class="tit">STR<br />(미처리)</span>
				<span class="gun"><em>2</em>건</span>
			</div>
		</li>
		<li>
			<div class="sign">
				<div class="inner"></div>
				<span class="tit">책임자<br />승인처리</span>
				<span class="gun"><em>0</em>건</span>
			</div>
		</li>
		<li>
			<div class="sign on">
				<div class="inner"></div>
				<span class="tit">STR<br />(미처리)</span>
				<span class="gun"><em>1</em>건</span>
			</div>
		</li>
	</ul>
	-->
	
	<div class="" style="margin-top: 50px;">
		<div>
			<h3>AXGrid 샘플</h3>
			<p></p>
		</div>
		
		<div style="clear: both;">
			<div id="AXGridTarget" style="height:300px;"></div>
		</div>
	</div>


	<!-- /visual -->
	<div class="visual">
		<p>현 시스템은 FATCA 업무와 관련되어 인가된 사용자에 한해 사용할 수 있습니다.<br />비 인가자의 불법적인 접근시도는 보안업무취급규정 또는 관련 국내법에 의해 처벌받을 수 있습니다.</p>		
	</div><!-- //visual -->
	
</div><!-- //container -->  

<!--footer부분-->			
<%@ include file="/WEB-INF/jsp/include/common_footer.jsp" %>			
<!--footer부분//-->

</body>
</html>