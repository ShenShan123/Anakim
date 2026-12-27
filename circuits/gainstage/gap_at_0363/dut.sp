* Analog Circuits SKY130, analogtobi_0363. See docs/source-audit.md.
.subckt gap_at_0363 vb1 vb2 vb3 vb4 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vb1 n12 vss ${nmos} ${width}
${prefix}2 vout1 vb1 n13 vss ${nmos} ${width}
${prefix}3 n12 vin2 n14 vss ${nmos} ${width}
${prefix}4 n13 vin1 n14 vss ${nmos} ${width}
${prefix}5 n14 vb4 vss vss ${nmos} ${width}
${prefix}6 n11 vb3 vdd vdd ${pmos} ${mir}
${prefix}7 n10 vb3 vdd vdd ${pmos} ${mir}
${prefix}8 vout2 vb2 n11 n11 ${pmos} ${mir}
${prefix}9 vout1 vb2 n10 n10 ${pmos} ${mir}
.ends gap_at_0363
