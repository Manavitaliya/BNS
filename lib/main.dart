import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

const navy = Color(0xFF172B62);
const navy2 = Color(0xFF243D7A);
const ink = Color(0xFF17213C);
const muted = Color(0xFF68738D);
const canvas = Color(0xFFF5F6FB);
const line = Color(0xFFE7EAF3);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: navy,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  runApp(const BnsApp());
}

class BnsApp extends StatelessWidget {
  const BnsApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'BNS 2023', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme.fromSeed(seedColor: navy, primary: navy, surface: Colors.white),
      fontFamily: 'Roboto', appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: Colors.white, elevation: 0),
    ), home: const BnsHome(),
  );
}

class BnsHome extends StatefulWidget { const BnsHome({super.key}); @override State<BnsHome> createState()=>_BnsHomeState(); }
class _BnsHomeState extends State<BnsHome> {
  Map<String,dynamic> data={}; List<Map<String,dynamic>> sections=[]; List<Map<String,dynamic>> chapters=[];
  int tab=0; String query=''; bool loading=true; Set<String> bookmarks={}; List<String> recent=[];
  @override void initState(){super.initState(); _load();}
  Future<void> _load() async {
    final raw=await rootBundle.loadString('assets/data/bns.json'); final decoded=jsonDecode(raw) as Map<String,dynamic>;
    final prefs=await SharedPreferences.getInstance();
    setState(() { data=decoded; sections=List<Map<String,dynamic>>.from(decoded['sections'].map((e)=>Map<String,dynamic>.from(e))); chapters=List<Map<String,dynamic>>.from(decoded['chapters'].map((e)=>Map<String,dynamic>.from(e))); bookmarks=(prefs.getStringList('bookmarks')??[]).toSet(); recent=prefs.getStringList('recent')??[]; loading=false; });
  }
  Future<void> _toggleBookmark(String id) async { setState(() { if(bookmarks.contains(id)){bookmarks.remove(id);}else{bookmarks.add(id);} }); final p=await SharedPreferences.getInstance(); await p.setStringList('bookmarks',bookmarks.toList()); }
  Future<void> _visited(String id) async { recent.remove(id); recent.insert(0,id); if(recent.length>12) recent=recent.take(12).toList(); final p=await SharedPreferences.getInstance(); await p.setStringList('recent',recent); }
  Map<String,dynamic>? sectionById(String id){try{return sections.firstWhere((s)=>s['id'].toString()==id);}catch(_){return null;}}
  void openSection(Map<String,dynamic> s){_visited(s['id'].toString()); Navigator.push(context,MaterialPageRoute(builder:(_)=>SectionPage(section:s,allSections:sections,bookmarks:bookmarks,onBookmark:_toggleBookmark,onOpen:(x){_visited(x['id'].toString());})));}
  List<Map<String,dynamic>> get filtered { final q=query.trim().toLowerCase(); if(q.isEmpty)return sections; return sections.where((s)=>('${s['id']} ${s['title']} ${s['chapterTitle']} ${s['text']}').toLowerCase().contains(q)).toList(); }
  @override Widget build(BuildContext context){ if(loading)return const Scaffold(body:Center(child:CircularProgressIndicator(color:navy))); return Scaffold(
    body: SafeArea(child: Column(children:[_topBar(),Expanded(child:IndexedStack(index:tab,children:[_dashboard(),_chaptersPage(),_searchPage(),_bookmarksPage()]))])),
    bottomNavigationBar: NavigationBar(height:68,selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),backgroundColor:Colors.white,indicatorColor:const Color(0xFFE8EDFF),destinations:const [NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home),label:'Home'),NavigationDestination(icon:Icon(Icons.menu_book_outlined),selectedIcon:Icon(Icons.menu_book),label:'Chapters'),NavigationDestination(icon:Icon(Icons.search),label:'Search'),NavigationDestination(icon:Icon(Icons.bookmark_border),selectedIcon:Icon(Icons.bookmark),label:'Saved')]),
  ); }
  Widget _topBar()=>Container(color:navy,padding:const EdgeInsets.fromLTRB(20,12,20,18),child:Row(children:[Container(width:42,height:42,decoration:BoxDecoration(color:Colors.white.withOpacity(.12),borderRadius:BorderRadius.circular(13)),child:const Icon(Icons.account_balance,color:Colors.white,size:25)),const SizedBox(width:12),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('BHARATIYA NYAYA SANHITA',style:TextStyle(color:Color(0xFFBFCBF0),fontSize:9,fontWeight:FontWeight.w700,letterSpacing:1.3)),Text('BNS • 2023',style:TextStyle(color:Colors.white,fontSize:19,fontWeight:FontWeight.w800))])),Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:7),decoration:BoxDecoration(color:Colors.white.withOpacity(.12),borderRadius:BorderRadius.circular(20)),child:const Text('ENGLISH',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w700,fontSize:10,letterSpacing:.7)))]));
  Widget _dashboard()=>ListView(padding:const EdgeInsets.fromLTRB(18,20,18,24),children:[
    Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[navy,Color(0xFF34549A)],begin:Alignment.topLeft,end:Alignment.bottomRight),borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('THE BHARATIYA NYAYA SANHITA, 2023',style:TextStyle(color:Color(0xFFCAD5F4),fontSize:10,fontWeight:FontWeight.w700,letterSpacing:1)),const SizedBox(height:12),const Text('Explore the law.\nOne section at a time.',style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.w800,height:1.18)),const SizedBox(height:12),Text('Act No. 45 of 2023  •  20 Chapters  •  358 Sections',style:TextStyle(color:Colors.white.withOpacity(.8),fontSize:11)),const SizedBox(height:17),SizedBox(height:44,child:TextField(onSubmitted:(v){setState(()=>query=v);setState(()=>tab=2);},decoration:InputDecoration(hintText:'Search sections, offences…',hintStyle:const TextStyle(color:muted,fontSize:13),prefixIcon:const Icon(Icons.search,color:navy),filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(13),borderSide:BorderSide.none),contentPadding:EdgeInsets.zero)))])),
    const SizedBox(height:22),const _SectionHeading('QUICK ACCESS','Find what you need'),GridView.count(crossAxisCount:2,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisSpacing:12,mainAxisSpacing:12,childAspectRatio:1.7,children:[_quickCard(Icons.account_tree_outlined,'Browse chapters','20 chapters',const Color(0xFFE8EEFF),()=>setState(()=>tab=1)),_quickCard(Icons.manage_search,'Search sections','358 provisions',const Color(0xFFF1EAFE),()=>setState(()=>tab=2)),_quickCard(Icons.bookmark_outline,'Bookmarks','${bookmarks.length} saved',const Color(0xFFE6F5EF),()=>setState(()=>tab=3)),_quickCard(Icons.history,'Recently viewed','${recent.length} sections',const Color(0xFFFFF0E3),()=>_showRecent())]),
    const SizedBox(height:24),const _SectionHeading('BROWSE THE SANHITA','Chapter index'),...chapters.take(5).map((c)=>_chapterTile(c,compact:true)),TextButton(onPressed:()=>setState(()=>tab=1),child:const Text('View all 20 chapters  →',style:TextStyle(fontWeight:FontWeight.w700))),
    const SizedBox(height:10),Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFFFFF4E4),borderRadius:BorderRadius.circular(16)),child:const Row(children:[Icon(Icons.info_outline,color:Color(0xFF94631F)),SizedBox(width:10),Expanded(child:Text('Bare Act reader. Read statutory text in its original wording. Check the latest Gazette for legal use.',style:TextStyle(color:Color(0xFF76521F),fontSize:11,height:1.4))) ]))
  ]);
  Widget _quickCard(IconData icon,String title,String sub,Color color,VoidCallback tap)=>Material(color:Colors.white,borderRadius:BorderRadius.circular(18),child:InkWell(borderRadius:BorderRadius.circular(18),onTap:tap,child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(border:Border.all(color:line),borderRadius:BorderRadius.circular(18)),child:Row(children:[Container(width:40,height:40,decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(13)),child:Icon(icon,color:navy)),const SizedBox(width:10),Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:ink,fontWeight:FontWeight.w700,fontSize:12)),Text(sub,style:const TextStyle(color:muted,fontSize:10))]))]))));
  Widget _chaptersPage()=>ListView(padding:const EdgeInsets.all(18),children:[const _PageTitle('Chapters','Browse all 20 chapters of the Sanhita.'),const SizedBox(height:14),...chapters.map((c)=>_chapterTile(c))]);
  Widget _chapterTile(Map<String,dynamic> c,{bool compact=false}) {final color=_chapterColor(chapters.indexOf(c)); return Card(color:Colors.white,elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:const BorderSide(color:line)),margin:const EdgeInsets.only(bottom:10),child:InkWell(borderRadius:BorderRadius.circular(16),onTap:()=>_showChapter(c),child:Padding(padding:const EdgeInsets.all(13),child:Row(children:[Container(width:39,height:39,alignment:Alignment.center,decoration:BoxDecoration(color:color.withOpacity(.13),borderRadius:BorderRadius.circular(13)),child:Text(c['number'].toString(),style:TextStyle(color:color,fontWeight:FontWeight.w800,fontSize:13))),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(c['title'].toString(),maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:ink,fontWeight:FontWeight.w700,fontSize:12)),const SizedBox(height:4),Text('Sections ${c['start']}–${c['end']}',style:const TextStyle(color:muted,fontSize:10))])),const Icon(Icons.chevron_right,color:navy)]))));}
  Color _chapterColor(int i)=>[const Color(0xFF3776D6),const Color(0xFF238A91),const Color(0xFF26977B),const Color(0xFFD18A27),const Color(0xFF8758C7),const Color(0xFFCA6541)][i%6];
  void _showChapter(Map<String,dynamic> c){final list=sections.where((s)=>s['chapter']==c['number']).toList(); Navigator.push(context,MaterialPageRoute(builder:(_)=>SectionListPage(title:'Chapter ${c['number']}',subtitle:c['title'].toString(),sections:list,onOpen:openSection)));}
  Widget _searchPage()=>Column(children:[Padding(padding:const EdgeInsets.fromLTRB(18,18,18,8),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const _PageTitle('Search','Find a section by number, title or keyword.'),const SizedBox(height:14),TextField(onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(hintText:'e.g. murder, theft, 103…',prefixIcon:const Icon(Icons.search,color:navy),suffixIcon:query.isNotEmpty?IconButton(onPressed:()=>setState(()=>query=''),icon:const Icon(Icons.close)):null,filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:line)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:line))))])),Expanded(child:ListView(padding:const EdgeInsets.fromLTRB(18,8,18,18),children:[Text('${filtered.length} sections',style:const TextStyle(color:muted,fontSize:11,fontWeight:FontWeight.w600)),const SizedBox(height:8),...filtered.take(150).map((s)=>_sectionRow(s,openSection))]))]);
  Widget _bookmarksPage()=>ListView(padding:const EdgeInsets.all(18),children:[const _PageTitle('Saved sections','Your bookmarked provisions.'),const SizedBox(height:14),if(bookmarks.isEmpty)const _EmptyState(icon:Icons.bookmark_border,title:'No bookmarks yet',message:'Open any section and tap the bookmark icon to save it.'),...sections.where((s)=>bookmarks.contains(s['id'].toString())).map((s)=>_sectionRow(s,openSection))]);
  Widget _sectionRow(Map<String,dynamic> s,void Function(Map<String,dynamic>) onOpen)=>Card(color:Colors.white,elevation:0,margin:const EdgeInsets.only(bottom:8),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14),side:const BorderSide(color:line)),child:ListTile(onTap:()=>onOpen(s),contentPadding:const EdgeInsets.symmetric(horizontal:13,vertical:4),leading:Container(width:48,height:38,alignment:Alignment.center,decoration:BoxDecoration(color:const Color(0xFFEAF0FF),borderRadius:BorderRadius.circular(10)),child:Text('§ ${s['id']}',style:const TextStyle(color:navy,fontWeight:FontWeight.w800,fontSize:11))),title:Text(s['title'].toString(),style:const TextStyle(color:ink,fontWeight:FontWeight.w700,fontSize:12),maxLines:2,overflow:TextOverflow.ellipsis),subtitle:Text('CHAPTER ${s['chapter']}  •  ${s['chapterTitle']}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:muted,fontSize:9)),trailing:const Icon(Icons.chevron_right,color:navy)));
  void _showRecent(){final list=recent.map(sectionById).whereType<Map<String,dynamic>>().toList();Navigator.push(context,MaterialPageRoute(builder:(_)=>SectionListPage(title:'Recently viewed',subtitle:'Your recent reading history.',sections:list,onOpen:openSection)));}
}

class SectionListPage extends StatelessWidget {final String title,subtitle;final List<Map<String,dynamic>> sections;final void Function(Map<String,dynamic>) onOpen;const SectionListPage({super.key,required this.title,required this.subtitle,required this.sections,required this.onOpen});@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(title,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w700))),body:ListView(padding:const EdgeInsets.all(18),children:[Text(subtitle,style:const TextStyle(color:muted,fontSize:11)),const SizedBox(height:14),...sections.map((s)=>Card(color:Colors.white,elevation:0,margin:const EdgeInsets.only(bottom:8),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14),side:const BorderSide(color:line)),child:ListTile(onTap:()=>onOpen(s),leading:Text('§ ${s['id']}',style:const TextStyle(color:navy,fontWeight:FontWeight.w800)),title:Text(s['title'].toString(),style:const TextStyle(fontSize:12,fontWeight:FontWeight.w700,color:ink)),subtitle:Text('Chapter ${s['chapter']}',style:const TextStyle(fontSize:10,color:muted)),trailing:const Icon(Icons.chevron_right,color:navy))))]));}}

class SectionPage extends StatefulWidget {
  final Map<String, dynamic> section;
  final List<Map<String, dynamic>> allSections;
  final Set<String> bookmarks;
  final Future<void> Function(String) onBookmark;
  final void Function(Map<String, dynamic>) onOpen;

  const SectionPage({
    super.key,
    required this.section,
    required this.allSections,
    required this.bookmarks,
    required this.onBookmark,
    required this.onOpen,
  });

  @override
  State<SectionPage> createState() => _SectionPageState();
}

class _SectionPageState extends State<SectionPage> {
  bool panelOpen = false;
  int panelTab = 0;

  bool get saved => widget.bookmarks.contains(widget.section['id'].toString());

  @override
  Widget build(BuildContext context) {
    final s = widget.section;
    final id = s['id'].toString();
    final idx = widget.allSections.indexWhere((x) => x['id'].toString() == id);

    return Scaffold(
      appBar: AppBar(
        title: Text('Section $id', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            onPressed: () async {
              await widget.onBookmark(id);
              setState(() {});
            },
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(17, 18, 17, 120),
            children: [
              Container(
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFE5EBFF), Color(0xFFF0EDFF)]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CHAPTER ${s['chapter']}  •  ${s['chapterTitle']}', style: const TextStyle(color: navy2, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: .6)),
                    const SizedBox(height: 12),
                    Text('SECTION $id', style: const TextStyle(color: navy, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
                    const SizedBox(height: 4),
                    Text(s['title'].toString(), style: const TextStyle(color: ink, fontSize: 21, fontWeight: FontWeight.w800, height: 1.2)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(child: Text('STATUTORY TEXT', style: TextStyle(color: muted, fontWeight: FontWeight.w800, fontSize: 10, letterSpacing: 1))),
                  IconButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: 'Section $id. ${s['title']}\n${s['text']}'));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Section text copied')));
                    },
                    icon: const Icon(Icons.copy_outlined, size: 18, color: navy),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: line)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(children: [
                      Icon(Icons.verified_outlined, color: Color(0xFF3B8B70), size: 17),
                      SizedBox(width: 7),
                      Text('ORIGINAL PROVISION', style: TextStyle(color: muted, fontWeight: FontWeight.w800, fontSize: 9, letterSpacing: .7)),
                    ]),
                    const SizedBox(height: 12),
                    ..._legalLines(s['text'].toString()),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: idx > 0 ? () {
                        final previous = widget.allSections[idx - 1];
                        widget.onOpen(previous);
                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => SectionPage(section: previous, allSections: widget.allSections, bookmarks: widget.bookmarks, onBookmark: widget.onBookmark, onOpen: widget.onOpen)));
                      } : null,
                      icon: const Icon(Icons.arrow_back, size: 16),
                      label: const Text('Previous'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: idx < widget.allSections.length - 1 ? () {
                        final next = widget.allSections[idx + 1];
                        widget.onOpen(next);
                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => SectionPage(section: next, allSections: widget.allSections, bookmarks: widget.bookmarks, onBookmark: widget.onBookmark, onOpen: widget.onOpen)));
                      } : null,
                      icon: const Icon(Icons.arrow_forward, size: 16),
                      label: const Text('Next'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
                boxShadow: [BoxShadow(color: navy.withOpacity(.12), blurRadius: 20, offset: const Offset(0, -5))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => setState(() => panelOpen = !panelOpen),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
                      child: Column(
                        children: [
                          Container(width: 38, height: 4, decoration: BoxDecoration(color: const Color(0xFFD3D9E8), borderRadius: BorderRadius.circular(4))),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.auto_awesome_mosaic_outlined, color: navy, size: 19),
                              const SizedBox(width: 9),
                              const Expanded(child: Text('CONTEXT PANEL', style: TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: .6))),
                              Text(panelOpen ? 'Collapse' : 'Explore', style: const TextStyle(color: navy, fontWeight: FontWeight.w700, fontSize: 11)),
                              Icon(panelOpen ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up, color: navy),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (panelOpen) ...[
                    _panelTabs(),
                    SizedBox(height: 230, child: _panelContent(s)),
                  ] else
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      child: Row(
                        children: [
                          _miniAction(Icons.account_tree_outlined, 'Related', () => _openPanel(0)),
                          _miniAction(Icons.gavel_outlined, 'Case laws', () => _openPanel(1)),
                          _miniAction(Icons.lightbulb_outline, 'Insights', () => _openPanel(2)),
                          _miniAction(Icons.note_add_outlined, 'Notes', () => _openPanel(3)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openPanel(int tab) => setState(() {
    panelOpen = true;
    panelTab = tab;
  });

  Widget _miniAction(IconData icon, String title, VoidCallback action) => Expanded(
    child: TextButton.icon(
      onPressed: action,
      icon: Icon(icon, size: 16),
      label: Text(title, style: const TextStyle(fontSize: 10)),
      style: TextButton.styleFrom(foregroundColor: navy),
    ),
  );

  Widget _panelTabs() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(
      children: ['Related sections', 'Case laws', 'Quick insights', 'My notes'].asMap().entries.map((entry) => Padding(
        padding: const EdgeInsets.only(right: 7),
        child: ChoiceChip(
          label: Text(entry.value, style: const TextStyle(fontSize: 10)),
          selected: panelTab == entry.key,
          onSelected: (_) => setState(() => panelTab = entry.key),
          selectedColor: const Color(0xFFE7EDFF),
          labelStyle: TextStyle(color: panelTab == entry.key ? navy : muted, fontWeight: FontWeight.w700),
          side: BorderSide.none,
        ),
      )).toList(),
    ),
  );

  Widget _panelContent(Map<String, dynamic> s) {
    if (panelTab == 0) {
      final id = int.tryParse(s['id'].toString()) ?? 0;
      final related = widget.allSections.where((x) {
        final number = int.tryParse(x['id'].toString()) ?? 0;
        return (number - id).abs() <= 2 && number != id;
      }).toList();
      return ListView(
        padding: const EdgeInsets.all(14),
        children: related.map((x) => ListTile(
          dense: true,
          leading: const Icon(Icons.link, color: navy, size: 18),
          title: Text('Section ${x['id']} — ${x['title']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ink)),
          onTap: () {
            widget.onOpen(x);
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => SectionPage(section: x, allSections: widget.allSections, bookmarks: widget.bookmarks, onBookmark: widget.onBookmark, onOpen: widget.onOpen)));
          },
        )).toList(),
      );
    }
    if (panelTab == 1) {
      return const _PanelInfo(icon: Icons.gavel_outlined, title: 'Case-law research', message: 'Case-law references are not embedded yet. This panel is reserved for verified judgments linked to this provision.');
    }
    if (panelTab == 2) {
      return const _PanelInfo(icon: Icons.lightbulb_outline, title: 'Quick insights', message: 'This panel will contain a plain-language explanation, key ingredients and important exam points. The statutory text above remains unchanged.');
    }
    return _NotesPanel(sectionId: s['id'].toString());
  }

  List<Widget> _legalLines(String text) {
    final lines = text.split('\n');
    return lines.map((line) {
      final t = line.trim();
      if (t.isEmpty) return const SizedBox(height: 7);
      final lower = t.toLowerCase();
      Color bg = Colors.transparent;
      Color border = Colors.transparent;
      double left = 0;
      FontWeight weight = FontWeight.w400;
      Color fg = ink;
      if (RegExp(r'^\([0-9]+\)').hasMatch(t)) {
        bg = const Color(0xFFEAF0FF); border = const Color(0xFFCCD8FF); left = 7; weight = FontWeight.w600;
      } else if (RegExp(r'^\([a-z]\)').hasMatch(t)) {
        bg = const Color(0xFFF0EAFE); border = const Color(0xFFDED0FA); left = 23; weight = FontWeight.w600;
      } else if (RegExp(r'^\([ivxlcdm]+\)').hasMatch(t)) {
        bg = const Color(0xFFE8F5F0); border = const Color(0xFFCDE9DD); left = 39;
      } else if (lower.startsWith('explanation')) {
        bg = const Color(0xFFE8F4FF); border = const Color(0xFFCBE4FA); left = 8; weight = FontWeight.w700;
      } else if (lower.startsWith('illustration')) {
        bg = const Color(0xFFFFF2DF); border = const Color(0xFFF5DDB7); left = 8; weight = FontWeight.w700; fg = const Color(0xFF77501D);
      } else if (lower.startsWith('provided that') || lower.startsWith('provided further')) {
        bg = const Color(0xFFFFF5E8); border = const Color(0xFFF4E2C6); left = 16;
      } else if (lower.startsWith('exception')) {
        bg = const Color(0xFFEAF6EF); border = const Color(0xFFCDE8D7); left = 8; weight = FontWeight.w700;
      }
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 7),
        padding: EdgeInsets.fromLTRB(10 + left, 10, 10, 10),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(11), border: border == Colors.transparent ? null : Border.all(color: border)),
        child: Text(t, style: TextStyle(color: fg, fontSize: 13, height: 1.48, fontWeight: weight)),
      );
    }).toList();
  }
}

class _NotesPanel extends StatefulWidget {final String sectionId;const _NotesPanel({required this.sectionId});@override State<_NotesPanel> createState()=>_NotesPanelState();}
class _NotesPanelState extends State<_NotesPanel>{final controller=TextEditingController();bool loaded=false;@override void didChangeDependencies(){super.didChangeDependencies();if(!loaded){loaded=true;SharedPreferences.getInstance().then((p){controller.text=p.getString('note_${widget.sectionId}')??'';if(mounted)setState((){});});}}@override void dispose(){controller.dispose();super.dispose();}@override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(14),child:Column(children:[TextField(controller:controller,maxLines:4,decoration:InputDecoration(hintText:'Write your personal note for Section ${widget.sectionId}…',filled:true,fillColor:canvas,border:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:BorderSide.none))),const SizedBox(height:8),Align(alignment:Alignment.centerRight,child:FilledButton.tonal(onPressed:()async{final p=await SharedPreferences.getInstance();await p.setString('note_${widget.sectionId}',controller.text);if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Note saved on this device.')));},child:const Text('Save note')))]));}
class _PanelInfo extends StatelessWidget {final IconData icon;final String title,message;const _PanelInfo({required this.icon,required this.title,required this.message});@override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(18),child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFFF3F5FC),borderRadius:BorderRadius.circular(14)),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:navy),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:ink,fontWeight:FontWeight.w800)),const SizedBox(height:5),Text(message,style:const TextStyle(color:muted,fontSize:11,height:1.45))]))])));}

class _SectionHeading extends StatelessWidget {final String title,sub;const _SectionHeading(this.title,this.sub);@override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.only(bottom:12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:navy,fontSize:9,fontWeight:FontWeight.w800,letterSpacing:1.1)),const SizedBox(height:4),Text(sub,style:const TextStyle(color:ink,fontSize:17,fontWeight:FontWeight.w800))]));}
class _PageTitle extends StatelessWidget {final String title,sub;const _PageTitle(this.title,this.sub);@override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:ink,fontSize:23,fontWeight:FontWeight.w800)),const SizedBox(height:4),Text(sub,style:const TextStyle(color:muted,fontSize:11))]);}
class _EmptyState extends StatelessWidget {final IconData icon;final String title,message;const _EmptyState({required this.icon,required this.title,required this.message});@override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(26),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18),border:Border.all(color:line)),child:Column(children:[Icon(icon,color:navy,size:34),const SizedBox(height:10),Text(title,style:const TextStyle(color:ink,fontWeight:FontWeight.w800)),const SizedBox(height:5),Text(message,textAlign:TextAlign.center,style:const TextStyle(color:muted,fontSize:11))]));}
