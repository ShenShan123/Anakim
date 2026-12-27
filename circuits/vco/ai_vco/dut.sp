* Adapted from AICircuit. See docs/source-audit.md.
.subckt ai_vco sel op om vdd vss
${prefix}vn5 vnet16 vnet16 vss vss ${nmos} ${mir} M=8
${prefix}vn4 vnet1 vnet16 vss vss ${nmos} ${mir} M=8
${prefix}vn3 sel om sel vss ${nmos} ${mir} M=8
${prefix}vn2 sel op sel vss ${nmos} ${mir} M=8
${prefix}vn1 op om vnet1 vss ${nmos} ${width} M=8
${prefix}vn0 om op vnet1 vss ${nmos} ${width} M=8
Gvi0 vdd vnet16 cur='vb*200u'
Cv1 vdd om 1p
Cv0 vdd op 1p
Rv1 vdd om 10k
Rv0 vdd op 10k
RLv1 vdd wLv1 1
Lv1 wLv1 om 20n
RLv0 vdd wLv0 1
Lv0 wLv0 op 20n
.ends ai_vco
