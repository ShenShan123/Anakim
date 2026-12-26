* Anakim linearizer distributed, 272 paths. See docs/modules.md.
* Adapted SkyWater gates. Copyright 2020 The SkyWater PDK Authors, Apache-2.0.
.subckt hd_inv_1 a y vdd vss
${prefix}h0_0 vss a y vss ${nmos} ${width}
${prefix}h0_1 vdd a y vdd ${pmos} ${mir}
.ends hd_inv_1

.subckt tapcell sig ref bus vdd vss
Ri sig x 'rk*10k'
Rf x y 'rk*12k'
Rb x ref 'rk*20k'
Xpre x y vdd vss hd_inv_1
Xbuf y bit vdd vss hd_inv_1
Rsum bit bus 'rk*8k'
.ends tapcell

.subckt combiner bus out vss
Rcombine bus out 'rk*100'
Rterm bus vss 'rk*200k'
.ends combiner

.subckt bank_linearizer_distributed_272 vin out vdd vss
Rtap0 vss ref1 'rk*1k'
Rtap1 ref1 ref2 'rk*1k'
Rtap2 ref2 ref3 'rk*1k'
Rtap3 ref3 ref4 'rk*1k'
Rtap4 ref4 ref5 'rk*1k'
Rtap5 ref5 ref6 'rk*1k'
Rtap6 ref6 ref7 'rk*1k'
Rtap7 ref7 ref8 'rk*1k'
Rtap8 ref8 ref9 'rk*1k'
Rtap9 ref9 ref10 'rk*1k'
Rtap10 ref10 ref11 'rk*1k'
Rtap11 ref11 ref12 'rk*1k'
Rtap12 ref12 ref13 'rk*1k'
Rtap13 ref13 ref14 'rk*1k'
Rtap14 ref14 ref15 'rk*1k'
Rtap15 ref15 ref16 'rk*1k'
Rtap16 ref16 ref17 'rk*1k'
Rtap17 ref17 ref18 'rk*1k'
Rtap18 ref18 ref19 'rk*1k'
Rtap19 ref19 ref20 'rk*1k'
Rtap20 ref20 ref21 'rk*1k'
Rtap21 ref21 ref22 'rk*1k'
Rtap22 ref22 ref23 'rk*1k'
Rtap23 ref23 ref24 'rk*1k'
Rtap24 ref24 ref25 'rk*1k'
Rtap25 ref25 ref26 'rk*1k'
Rtap26 ref26 ref27 'rk*1k'
Rtap27 ref27 ref28 'rk*1k'
Rtap28 ref28 ref29 'rk*1k'
Rtap29 ref29 ref30 'rk*1k'
Rtap30 ref30 ref31 'rk*1k'
Rtap31 ref31 ref32 'rk*1k'
Rtap32 ref32 ref33 'rk*1k'
Rtap33 ref33 ref34 'rk*1k'
Rtap34 ref34 ref35 'rk*1k'
Rtap35 ref35 ref36 'rk*1k'
Rtap36 ref36 ref37 'rk*1k'
Rtap37 ref37 ref38 'rk*1k'
Rtap38 ref38 ref39 'rk*1k'
Rtap39 ref39 ref40 'rk*1k'
Rtap40 ref40 ref41 'rk*1k'
Rtap41 ref41 ref42 'rk*1k'
Rtap42 ref42 ref43 'rk*1k'
Rtap43 ref43 ref44 'rk*1k'
Rtap44 ref44 ref45 'rk*1k'
Rtap45 ref45 ref46 'rk*1k'
Rtap46 ref46 ref47 'rk*1k'
Rtap47 ref47 ref48 'rk*1k'
Rtap48 ref48 ref49 'rk*1k'
Rtap49 ref49 ref50 'rk*1k'
Rtap50 ref50 ref51 'rk*1k'
Rtap51 ref51 ref52 'rk*1k'
Rtap52 ref52 ref53 'rk*1k'
Rtap53 ref53 ref54 'rk*1k'
Rtap54 ref54 ref55 'rk*1k'
Rtap55 ref55 ref56 'rk*1k'
Rtap56 ref56 ref57 'rk*1k'
Rtap57 ref57 ref58 'rk*1k'
Rtap58 ref58 ref59 'rk*1k'
Rtap59 ref59 ref60 'rk*1k'
Rtap60 ref60 ref61 'rk*1k'
Rtap61 ref61 ref62 'rk*1k'
Rtap62 ref62 ref63 'rk*1k'
Rtap63 ref63 ref64 'rk*1k'
Rtap64 ref64 ref65 'rk*1k'
Rtap65 ref65 ref66 'rk*1k'
Rtap66 ref66 ref67 'rk*1k'
Rtap67 ref67 ref68 'rk*1k'
Rtap68 ref68 ref69 'rk*1k'
Rtap69 ref69 ref70 'rk*1k'
Rtap70 ref70 ref71 'rk*1k'
Rtap71 ref71 ref72 'rk*1k'
Rtap72 ref72 ref73 'rk*1k'
Rtap73 ref73 ref74 'rk*1k'
Rtap74 ref74 ref75 'rk*1k'
Rtap75 ref75 ref76 'rk*1k'
Rtap76 ref76 ref77 'rk*1k'
Rtap77 ref77 ref78 'rk*1k'
Rtap78 ref78 ref79 'rk*1k'
Rtap79 ref79 ref80 'rk*1k'
Rtap80 ref80 ref81 'rk*1k'
Rtap81 ref81 ref82 'rk*1k'
Rtap82 ref82 ref83 'rk*1k'
Rtap83 ref83 ref84 'rk*1k'
Rtap84 ref84 ref85 'rk*1k'
Rtap85 ref85 ref86 'rk*1k'
Rtap86 ref86 ref87 'rk*1k'
Rtap87 ref87 ref88 'rk*1k'
Rtap88 ref88 ref89 'rk*1k'
Rtap89 ref89 ref90 'rk*1k'
Rtap90 ref90 ref91 'rk*1k'
Rtap91 ref91 ref92 'rk*1k'
Rtap92 ref92 ref93 'rk*1k'
Rtap93 ref93 ref94 'rk*1k'
Rtap94 ref94 ref95 'rk*1k'
Rtap95 ref95 ref96 'rk*1k'
Rtap96 ref96 ref97 'rk*1k'
Rtap97 ref97 ref98 'rk*1k'
Rtap98 ref98 ref99 'rk*1k'
Rtap99 ref99 ref100 'rk*1k'
Rtap100 ref100 ref101 'rk*1k'
Rtap101 ref101 ref102 'rk*1k'
Rtap102 ref102 ref103 'rk*1k'
Rtap103 ref103 ref104 'rk*1k'
Rtap104 ref104 ref105 'rk*1k'
Rtap105 ref105 ref106 'rk*1k'
Rtap106 ref106 ref107 'rk*1k'
Rtap107 ref107 ref108 'rk*1k'
Rtap108 ref108 ref109 'rk*1k'
Rtap109 ref109 ref110 'rk*1k'
Rtap110 ref110 ref111 'rk*1k'
Rtap111 ref111 ref112 'rk*1k'
Rtap112 ref112 ref113 'rk*1k'
Rtap113 ref113 ref114 'rk*1k'
Rtap114 ref114 ref115 'rk*1k'
Rtap115 ref115 ref116 'rk*1k'
Rtap116 ref116 ref117 'rk*1k'
Rtap117 ref117 ref118 'rk*1k'
Rtap118 ref118 ref119 'rk*1k'
Rtap119 ref119 ref120 'rk*1k'
Rtap120 ref120 ref121 'rk*1k'
Rtap121 ref121 ref122 'rk*1k'
Rtap122 ref122 ref123 'rk*1k'
Rtap123 ref123 ref124 'rk*1k'
Rtap124 ref124 ref125 'rk*1k'
Rtap125 ref125 ref126 'rk*1k'
Rtap126 ref126 ref127 'rk*1k'
Rtap127 ref127 ref128 'rk*1k'
Rtap128 ref128 ref129 'rk*1k'
Rtap129 ref129 ref130 'rk*1k'
Rtap130 ref130 ref131 'rk*1k'
Rtap131 ref131 ref132 'rk*1k'
Rtap132 ref132 ref133 'rk*1k'
Rtap133 ref133 ref134 'rk*1k'
Rtap134 ref134 ref135 'rk*1k'
Rtap135 ref135 ref136 'rk*1k'
Rtap136 ref136 ref137 'rk*1k'
Rtap137 ref137 ref138 'rk*1k'
Rtap138 ref138 ref139 'rk*1k'
Rtap139 ref139 ref140 'rk*1k'
Rtap140 ref140 ref141 'rk*1k'
Rtap141 ref141 ref142 'rk*1k'
Rtap142 ref142 ref143 'rk*1k'
Rtap143 ref143 ref144 'rk*1k'
Rtap144 ref144 ref145 'rk*1k'
Rtap145 ref145 ref146 'rk*1k'
Rtap146 ref146 ref147 'rk*1k'
Rtap147 ref147 ref148 'rk*1k'
Rtap148 ref148 ref149 'rk*1k'
Rtap149 ref149 ref150 'rk*1k'
Rtap150 ref150 ref151 'rk*1k'
Rtap151 ref151 ref152 'rk*1k'
Rtap152 ref152 ref153 'rk*1k'
Rtap153 ref153 ref154 'rk*1k'
Rtap154 ref154 ref155 'rk*1k'
Rtap155 ref155 ref156 'rk*1k'
Rtap156 ref156 ref157 'rk*1k'
Rtap157 ref157 ref158 'rk*1k'
Rtap158 ref158 ref159 'rk*1k'
Rtap159 ref159 ref160 'rk*1k'
Rtap160 ref160 ref161 'rk*1k'
Rtap161 ref161 ref162 'rk*1k'
Rtap162 ref162 ref163 'rk*1k'
Rtap163 ref163 ref164 'rk*1k'
Rtap164 ref164 ref165 'rk*1k'
Rtap165 ref165 ref166 'rk*1k'
Rtap166 ref166 ref167 'rk*1k'
Rtap167 ref167 ref168 'rk*1k'
Rtap168 ref168 ref169 'rk*1k'
Rtap169 ref169 ref170 'rk*1k'
Rtap170 ref170 ref171 'rk*1k'
Rtap171 ref171 ref172 'rk*1k'
Rtap172 ref172 ref173 'rk*1k'
Rtap173 ref173 ref174 'rk*1k'
Rtap174 ref174 ref175 'rk*1k'
Rtap175 ref175 ref176 'rk*1k'
Rtap176 ref176 ref177 'rk*1k'
Rtap177 ref177 ref178 'rk*1k'
Rtap178 ref178 ref179 'rk*1k'
Rtap179 ref179 ref180 'rk*1k'
Rtap180 ref180 ref181 'rk*1k'
Rtap181 ref181 ref182 'rk*1k'
Rtap182 ref182 ref183 'rk*1k'
Rtap183 ref183 ref184 'rk*1k'
Rtap184 ref184 ref185 'rk*1k'
Rtap185 ref185 ref186 'rk*1k'
Rtap186 ref186 ref187 'rk*1k'
Rtap187 ref187 ref188 'rk*1k'
Rtap188 ref188 ref189 'rk*1k'
Rtap189 ref189 ref190 'rk*1k'
Rtap190 ref190 ref191 'rk*1k'
Rtap191 ref191 ref192 'rk*1k'
Rtap192 ref192 ref193 'rk*1k'
Rtap193 ref193 ref194 'rk*1k'
Rtap194 ref194 ref195 'rk*1k'
Rtap195 ref195 ref196 'rk*1k'
Rtap196 ref196 ref197 'rk*1k'
Rtap197 ref197 ref198 'rk*1k'
Rtap198 ref198 ref199 'rk*1k'
Rtap199 ref199 ref200 'rk*1k'
Rtap200 ref200 ref201 'rk*1k'
Rtap201 ref201 ref202 'rk*1k'
Rtap202 ref202 ref203 'rk*1k'
Rtap203 ref203 ref204 'rk*1k'
Rtap204 ref204 ref205 'rk*1k'
Rtap205 ref205 ref206 'rk*1k'
Rtap206 ref206 ref207 'rk*1k'
Rtap207 ref207 ref208 'rk*1k'
Rtap208 ref208 ref209 'rk*1k'
Rtap209 ref209 ref210 'rk*1k'
Rtap210 ref210 ref211 'rk*1k'
Rtap211 ref211 ref212 'rk*1k'
Rtap212 ref212 ref213 'rk*1k'
Rtap213 ref213 ref214 'rk*1k'
Rtap214 ref214 ref215 'rk*1k'
Rtap215 ref215 ref216 'rk*1k'
Rtap216 ref216 ref217 'rk*1k'
Rtap217 ref217 ref218 'rk*1k'
Rtap218 ref218 ref219 'rk*1k'
Rtap219 ref219 ref220 'rk*1k'
Rtap220 ref220 ref221 'rk*1k'
Rtap221 ref221 ref222 'rk*1k'
Rtap222 ref222 ref223 'rk*1k'
Rtap223 ref223 ref224 'rk*1k'
Rtap224 ref224 ref225 'rk*1k'
Rtap225 ref225 ref226 'rk*1k'
Rtap226 ref226 ref227 'rk*1k'
Rtap227 ref227 ref228 'rk*1k'
Rtap228 ref228 ref229 'rk*1k'
Rtap229 ref229 ref230 'rk*1k'
Rtap230 ref230 ref231 'rk*1k'
Rtap231 ref231 ref232 'rk*1k'
Rtap232 ref232 ref233 'rk*1k'
Rtap233 ref233 ref234 'rk*1k'
Rtap234 ref234 ref235 'rk*1k'
Rtap235 ref235 ref236 'rk*1k'
Rtap236 ref236 ref237 'rk*1k'
Rtap237 ref237 ref238 'rk*1k'
Rtap238 ref238 ref239 'rk*1k'
Rtap239 ref239 ref240 'rk*1k'
Rtap240 ref240 ref241 'rk*1k'
Rtap241 ref241 ref242 'rk*1k'
Rtap242 ref242 ref243 'rk*1k'
Rtap243 ref243 ref244 'rk*1k'
Rtap244 ref244 ref245 'rk*1k'
Rtap245 ref245 ref246 'rk*1k'
Rtap246 ref246 ref247 'rk*1k'
Rtap247 ref247 ref248 'rk*1k'
Rtap248 ref248 ref249 'rk*1k'
Rtap249 ref249 ref250 'rk*1k'
Rtap250 ref250 ref251 'rk*1k'
Rtap251 ref251 ref252 'rk*1k'
Rtap252 ref252 ref253 'rk*1k'
Rtap253 ref253 ref254 'rk*1k'
Rtap254 ref254 ref255 'rk*1k'
Rtap255 ref255 ref256 'rk*1k'
Rtap256 ref256 ref257 'rk*1k'
Rtap257 ref257 ref258 'rk*1k'
Rtap258 ref258 ref259 'rk*1k'
Rtap259 ref259 ref260 'rk*1k'
Rtap260 ref260 ref261 'rk*1k'
Rtap261 ref261 ref262 'rk*1k'
Rtap262 ref262 ref263 'rk*1k'
Rtap263 ref263 ref264 'rk*1k'
Rtap264 ref264 ref265 'rk*1k'
Rtap265 ref265 ref266 'rk*1k'
Rtap266 ref266 ref267 'rk*1k'
Rtap267 ref267 ref268 'rk*1k'
Rtap268 ref268 ref269 'rk*1k'
Rtap269 ref269 ref270 'rk*1k'
Rtap270 ref270 ref271 'rk*1k'
Rtap271 ref271 ref272 'rk*1k'
Rtap272 ref272 vdd 'rk*1k'
Xcell0 vin ref1 bus0 vdd vss tapcell
Xcell1 vin ref2 bus0 vdd vss tapcell
Xcell2 vin ref3 bus0 vdd vss tapcell
Xcell3 vin ref4 bus0 vdd vss tapcell
Xcell4 vin ref5 bus0 vdd vss tapcell
Xcell5 vin ref6 bus0 vdd vss tapcell
Xcell6 vin ref7 bus0 vdd vss tapcell
Xcell7 vin ref8 bus0 vdd vss tapcell
Xcell8 vin ref9 bus1 vdd vss tapcell
Xcell9 vin ref10 bus1 vdd vss tapcell
Xcell10 vin ref11 bus1 vdd vss tapcell
Xcell11 vin ref12 bus1 vdd vss tapcell
Xcell12 vin ref13 bus1 vdd vss tapcell
Xcell13 vin ref14 bus1 vdd vss tapcell
Xcell14 vin ref15 bus1 vdd vss tapcell
Xcell15 vin ref16 bus1 vdd vss tapcell
Xcell16 vin ref17 bus2 vdd vss tapcell
Xcell17 vin ref18 bus2 vdd vss tapcell
Xcell18 vin ref19 bus2 vdd vss tapcell
Xcell19 vin ref20 bus2 vdd vss tapcell
Xcell20 vin ref21 bus2 vdd vss tapcell
Xcell21 vin ref22 bus2 vdd vss tapcell
Xcell22 vin ref23 bus2 vdd vss tapcell
Xcell23 vin ref24 bus2 vdd vss tapcell
Xcell24 vin ref25 bus3 vdd vss tapcell
Xcell25 vin ref26 bus3 vdd vss tapcell
Xcell26 vin ref27 bus3 vdd vss tapcell
Xcell27 vin ref28 bus3 vdd vss tapcell
Xcell28 vin ref29 bus3 vdd vss tapcell
Xcell29 vin ref30 bus3 vdd vss tapcell
Xcell30 vin ref31 bus3 vdd vss tapcell
Xcell31 vin ref32 bus3 vdd vss tapcell
Xcell32 vin ref33 bus4 vdd vss tapcell
Xcell33 vin ref34 bus4 vdd vss tapcell
Xcell34 vin ref35 bus4 vdd vss tapcell
Xcell35 vin ref36 bus4 vdd vss tapcell
Xcell36 vin ref37 bus4 vdd vss tapcell
Xcell37 vin ref38 bus4 vdd vss tapcell
Xcell38 vin ref39 bus4 vdd vss tapcell
Xcell39 vin ref40 bus4 vdd vss tapcell
Xcell40 vin ref41 bus5 vdd vss tapcell
Xcell41 vin ref42 bus5 vdd vss tapcell
Xcell42 vin ref43 bus5 vdd vss tapcell
Xcell43 vin ref44 bus5 vdd vss tapcell
Xcell44 vin ref45 bus5 vdd vss tapcell
Xcell45 vin ref46 bus5 vdd vss tapcell
Xcell46 vin ref47 bus5 vdd vss tapcell
Xcell47 vin ref48 bus5 vdd vss tapcell
Xcell48 vin ref49 bus6 vdd vss tapcell
Xcell49 vin ref50 bus6 vdd vss tapcell
Xcell50 vin ref51 bus6 vdd vss tapcell
Xcell51 vin ref52 bus6 vdd vss tapcell
Xcell52 vin ref53 bus6 vdd vss tapcell
Xcell53 vin ref54 bus6 vdd vss tapcell
Xcell54 vin ref55 bus6 vdd vss tapcell
Xcell55 vin ref56 bus6 vdd vss tapcell
Xcell56 vin ref57 bus7 vdd vss tapcell
Xcell57 vin ref58 bus7 vdd vss tapcell
Xcell58 vin ref59 bus7 vdd vss tapcell
Xcell59 vin ref60 bus7 vdd vss tapcell
Xcell60 vin ref61 bus7 vdd vss tapcell
Xcell61 vin ref62 bus7 vdd vss tapcell
Xcell62 vin ref63 bus7 vdd vss tapcell
Xcell63 vin ref64 bus7 vdd vss tapcell
Xcell64 vin ref65 bus8 vdd vss tapcell
Xcell65 vin ref66 bus8 vdd vss tapcell
Xcell66 vin ref67 bus8 vdd vss tapcell
Xcell67 vin ref68 bus8 vdd vss tapcell
Xcell68 vin ref69 bus8 vdd vss tapcell
Xcell69 vin ref70 bus8 vdd vss tapcell
Xcell70 vin ref71 bus8 vdd vss tapcell
Xcell71 vin ref72 bus8 vdd vss tapcell
Xcell72 vin ref73 bus9 vdd vss tapcell
Xcell73 vin ref74 bus9 vdd vss tapcell
Xcell74 vin ref75 bus9 vdd vss tapcell
Xcell75 vin ref76 bus9 vdd vss tapcell
Xcell76 vin ref77 bus9 vdd vss tapcell
Xcell77 vin ref78 bus9 vdd vss tapcell
Xcell78 vin ref79 bus9 vdd vss tapcell
Xcell79 vin ref80 bus9 vdd vss tapcell
Xcell80 vin ref81 bus10 vdd vss tapcell
Xcell81 vin ref82 bus10 vdd vss tapcell
Xcell82 vin ref83 bus10 vdd vss tapcell
Xcell83 vin ref84 bus10 vdd vss tapcell
Xcell84 vin ref85 bus10 vdd vss tapcell
Xcell85 vin ref86 bus10 vdd vss tapcell
Xcell86 vin ref87 bus10 vdd vss tapcell
Xcell87 vin ref88 bus10 vdd vss tapcell
Xcell88 vin ref89 bus11 vdd vss tapcell
Xcell89 vin ref90 bus11 vdd vss tapcell
Xcell90 vin ref91 bus11 vdd vss tapcell
Xcell91 vin ref92 bus11 vdd vss tapcell
Xcell92 vin ref93 bus11 vdd vss tapcell
Xcell93 vin ref94 bus11 vdd vss tapcell
Xcell94 vin ref95 bus11 vdd vss tapcell
Xcell95 vin ref96 bus11 vdd vss tapcell
Xcell96 vin ref97 bus12 vdd vss tapcell
Xcell97 vin ref98 bus12 vdd vss tapcell
Xcell98 vin ref99 bus12 vdd vss tapcell
Xcell99 vin ref100 bus12 vdd vss tapcell
Xcell100 vin ref101 bus12 vdd vss tapcell
Xcell101 vin ref102 bus12 vdd vss tapcell
Xcell102 vin ref103 bus12 vdd vss tapcell
Xcell103 vin ref104 bus12 vdd vss tapcell
Xcell104 vin ref105 bus13 vdd vss tapcell
Xcell105 vin ref106 bus13 vdd vss tapcell
Xcell106 vin ref107 bus13 vdd vss tapcell
Xcell107 vin ref108 bus13 vdd vss tapcell
Xcell108 vin ref109 bus13 vdd vss tapcell
Xcell109 vin ref110 bus13 vdd vss tapcell
Xcell110 vin ref111 bus13 vdd vss tapcell
Xcell111 vin ref112 bus13 vdd vss tapcell
Xcell112 vin ref113 bus14 vdd vss tapcell
Xcell113 vin ref114 bus14 vdd vss tapcell
Xcell114 vin ref115 bus14 vdd vss tapcell
Xcell115 vin ref116 bus14 vdd vss tapcell
Xcell116 vin ref117 bus14 vdd vss tapcell
Xcell117 vin ref118 bus14 vdd vss tapcell
Xcell118 vin ref119 bus14 vdd vss tapcell
Xcell119 vin ref120 bus14 vdd vss tapcell
Xcell120 vin ref121 bus15 vdd vss tapcell
Xcell121 vin ref122 bus15 vdd vss tapcell
Xcell122 vin ref123 bus15 vdd vss tapcell
Xcell123 vin ref124 bus15 vdd vss tapcell
Xcell124 vin ref125 bus15 vdd vss tapcell
Xcell125 vin ref126 bus15 vdd vss tapcell
Xcell126 vin ref127 bus15 vdd vss tapcell
Xcell127 vin ref128 bus15 vdd vss tapcell
Xcell128 vin ref129 bus16 vdd vss tapcell
Xcell129 vin ref130 bus16 vdd vss tapcell
Xcell130 vin ref131 bus16 vdd vss tapcell
Xcell131 vin ref132 bus16 vdd vss tapcell
Xcell132 vin ref133 bus16 vdd vss tapcell
Xcell133 vin ref134 bus16 vdd vss tapcell
Xcell134 vin ref135 bus16 vdd vss tapcell
Xcell135 vin ref136 bus16 vdd vss tapcell
Xcell136 vin ref137 bus17 vdd vss tapcell
Xcell137 vin ref138 bus17 vdd vss tapcell
Xcell138 vin ref139 bus17 vdd vss tapcell
Xcell139 vin ref140 bus17 vdd vss tapcell
Xcell140 vin ref141 bus17 vdd vss tapcell
Xcell141 vin ref142 bus17 vdd vss tapcell
Xcell142 vin ref143 bus17 vdd vss tapcell
Xcell143 vin ref144 bus17 vdd vss tapcell
Xcell144 vin ref145 bus18 vdd vss tapcell
Xcell145 vin ref146 bus18 vdd vss tapcell
Xcell146 vin ref147 bus18 vdd vss tapcell
Xcell147 vin ref148 bus18 vdd vss tapcell
Xcell148 vin ref149 bus18 vdd vss tapcell
Xcell149 vin ref150 bus18 vdd vss tapcell
Xcell150 vin ref151 bus18 vdd vss tapcell
Xcell151 vin ref152 bus18 vdd vss tapcell
Xcell152 vin ref153 bus19 vdd vss tapcell
Xcell153 vin ref154 bus19 vdd vss tapcell
Xcell154 vin ref155 bus19 vdd vss tapcell
Xcell155 vin ref156 bus19 vdd vss tapcell
Xcell156 vin ref157 bus19 vdd vss tapcell
Xcell157 vin ref158 bus19 vdd vss tapcell
Xcell158 vin ref159 bus19 vdd vss tapcell
Xcell159 vin ref160 bus19 vdd vss tapcell
Xcell160 vin ref161 bus20 vdd vss tapcell
Xcell161 vin ref162 bus20 vdd vss tapcell
Xcell162 vin ref163 bus20 vdd vss tapcell
Xcell163 vin ref164 bus20 vdd vss tapcell
Xcell164 vin ref165 bus20 vdd vss tapcell
Xcell165 vin ref166 bus20 vdd vss tapcell
Xcell166 vin ref167 bus20 vdd vss tapcell
Xcell167 vin ref168 bus20 vdd vss tapcell
Xcell168 vin ref169 bus21 vdd vss tapcell
Xcell169 vin ref170 bus21 vdd vss tapcell
Xcell170 vin ref171 bus21 vdd vss tapcell
Xcell171 vin ref172 bus21 vdd vss tapcell
Xcell172 vin ref173 bus21 vdd vss tapcell
Xcell173 vin ref174 bus21 vdd vss tapcell
Xcell174 vin ref175 bus21 vdd vss tapcell
Xcell175 vin ref176 bus21 vdd vss tapcell
Xcell176 vin ref177 bus22 vdd vss tapcell
Xcell177 vin ref178 bus22 vdd vss tapcell
Xcell178 vin ref179 bus22 vdd vss tapcell
Xcell179 vin ref180 bus22 vdd vss tapcell
Xcell180 vin ref181 bus22 vdd vss tapcell
Xcell181 vin ref182 bus22 vdd vss tapcell
Xcell182 vin ref183 bus22 vdd vss tapcell
Xcell183 vin ref184 bus22 vdd vss tapcell
Xcell184 vin ref185 bus23 vdd vss tapcell
Xcell185 vin ref186 bus23 vdd vss tapcell
Xcell186 vin ref187 bus23 vdd vss tapcell
Xcell187 vin ref188 bus23 vdd vss tapcell
Xcell188 vin ref189 bus23 vdd vss tapcell
Xcell189 vin ref190 bus23 vdd vss tapcell
Xcell190 vin ref191 bus23 vdd vss tapcell
Xcell191 vin ref192 bus23 vdd vss tapcell
Xcell192 vin ref193 bus24 vdd vss tapcell
Xcell193 vin ref194 bus24 vdd vss tapcell
Xcell194 vin ref195 bus24 vdd vss tapcell
Xcell195 vin ref196 bus24 vdd vss tapcell
Xcell196 vin ref197 bus24 vdd vss tapcell
Xcell197 vin ref198 bus24 vdd vss tapcell
Xcell198 vin ref199 bus24 vdd vss tapcell
Xcell199 vin ref200 bus24 vdd vss tapcell
Xcell200 vin ref201 bus25 vdd vss tapcell
Xcell201 vin ref202 bus25 vdd vss tapcell
Xcell202 vin ref203 bus25 vdd vss tapcell
Xcell203 vin ref204 bus25 vdd vss tapcell
Xcell204 vin ref205 bus25 vdd vss tapcell
Xcell205 vin ref206 bus25 vdd vss tapcell
Xcell206 vin ref207 bus25 vdd vss tapcell
Xcell207 vin ref208 bus25 vdd vss tapcell
Xcell208 vin ref209 bus26 vdd vss tapcell
Xcell209 vin ref210 bus26 vdd vss tapcell
Xcell210 vin ref211 bus26 vdd vss tapcell
Xcell211 vin ref212 bus26 vdd vss tapcell
Xcell212 vin ref213 bus26 vdd vss tapcell
Xcell213 vin ref214 bus26 vdd vss tapcell
Xcell214 vin ref215 bus26 vdd vss tapcell
Xcell215 vin ref216 bus26 vdd vss tapcell
Xcell216 vin ref217 bus27 vdd vss tapcell
Xcell217 vin ref218 bus27 vdd vss tapcell
Xcell218 vin ref219 bus27 vdd vss tapcell
Xcell219 vin ref220 bus27 vdd vss tapcell
Xcell220 vin ref221 bus27 vdd vss tapcell
Xcell221 vin ref222 bus27 vdd vss tapcell
Xcell222 vin ref223 bus27 vdd vss tapcell
Xcell223 vin ref224 bus27 vdd vss tapcell
Xcell224 vin ref225 bus28 vdd vss tapcell
Xcell225 vin ref226 bus28 vdd vss tapcell
Xcell226 vin ref227 bus28 vdd vss tapcell
Xcell227 vin ref228 bus28 vdd vss tapcell
Xcell228 vin ref229 bus28 vdd vss tapcell
Xcell229 vin ref230 bus28 vdd vss tapcell
Xcell230 vin ref231 bus28 vdd vss tapcell
Xcell231 vin ref232 bus28 vdd vss tapcell
Xcell232 vin ref233 bus29 vdd vss tapcell
Xcell233 vin ref234 bus29 vdd vss tapcell
Xcell234 vin ref235 bus29 vdd vss tapcell
Xcell235 vin ref236 bus29 vdd vss tapcell
Xcell236 vin ref237 bus29 vdd vss tapcell
Xcell237 vin ref238 bus29 vdd vss tapcell
Xcell238 vin ref239 bus29 vdd vss tapcell
Xcell239 vin ref240 bus29 vdd vss tapcell
Xcell240 vin ref241 bus30 vdd vss tapcell
Xcell241 vin ref242 bus30 vdd vss tapcell
Xcell242 vin ref243 bus30 vdd vss tapcell
Xcell243 vin ref244 bus30 vdd vss tapcell
Xcell244 vin ref245 bus30 vdd vss tapcell
Xcell245 vin ref246 bus30 vdd vss tapcell
Xcell246 vin ref247 bus30 vdd vss tapcell
Xcell247 vin ref248 bus30 vdd vss tapcell
Xcell248 vin ref249 bus31 vdd vss tapcell
Xcell249 vin ref250 bus31 vdd vss tapcell
Xcell250 vin ref251 bus31 vdd vss tapcell
Xcell251 vin ref252 bus31 vdd vss tapcell
Xcell252 vin ref253 bus31 vdd vss tapcell
Xcell253 vin ref254 bus31 vdd vss tapcell
Xcell254 vin ref255 bus31 vdd vss tapcell
Xcell255 vin ref256 bus31 vdd vss tapcell
Xcell256 vin ref257 bus32 vdd vss tapcell
Xcell257 vin ref258 bus32 vdd vss tapcell
Xcell258 vin ref259 bus32 vdd vss tapcell
Xcell259 vin ref260 bus32 vdd vss tapcell
Xcell260 vin ref261 bus32 vdd vss tapcell
Xcell261 vin ref262 bus32 vdd vss tapcell
Xcell262 vin ref263 bus32 vdd vss tapcell
Xcell263 vin ref264 bus32 vdd vss tapcell
Xcell264 vin ref265 bus33 vdd vss tapcell
Xcell265 vin ref266 bus33 vdd vss tapcell
Xcell266 vin ref267 bus33 vdd vss tapcell
Xcell267 vin ref268 bus33 vdd vss tapcell
Xcell268 vin ref269 bus33 vdd vss tapcell
Xcell269 vin ref270 bus33 vdd vss tapcell
Xcell270 vin ref271 bus33 vdd vss tapcell
Xcell271 vin ref272 bus33 vdd vss tapcell
Xsum0 bus0 out vss combiner
Xsum1 bus1 out vss combiner
Xsum2 bus2 out vss combiner
Xsum3 bus3 out vss combiner
Xsum4 bus4 out vss combiner
Xsum5 bus5 out vss combiner
Xsum6 bus6 out vss combiner
Xsum7 bus7 out vss combiner
Xsum8 bus8 out vss combiner
Xsum9 bus9 out vss combiner
Xsum10 bus10 out vss combiner
Xsum11 bus11 out vss combiner
Xsum12 bus12 out vss combiner
Xsum13 bus13 out vss combiner
Xsum14 bus14 out vss combiner
Xsum15 bus15 out vss combiner
Xsum16 bus16 out vss combiner
Xsum17 bus17 out vss combiner
Xsum18 bus18 out vss combiner
Xsum19 bus19 out vss combiner
Xsum20 bus20 out vss combiner
Xsum21 bus21 out vss combiner
Xsum22 bus22 out vss combiner
Xsum23 bus23 out vss combiner
Xsum24 bus24 out vss combiner
Xsum25 bus25 out vss combiner
Xsum26 bus26 out vss combiner
Xsum27 bus27 out vss combiner
Xsum28 bus28 out vss combiner
Xsum29 bus29 out vss combiner
Xsum30 bus30 out vss combiner
Xsum31 bus31 out vss combiner
Xsum32 bus32 out vss combiner
Xsum33 bus33 out vss combiner
Rhi vdd out 'rk*20k'
Rlo out vss 'rk*20k'
.ends bank_linearizer_distributed_272
