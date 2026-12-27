* Analog Circuits SKY130, analogtobi_0308. See docs/source-audit.md.
.subckt port_at_0308 vb1 vb2 vb3 vb4 vdd vout1 vout2 vss
${prefix}1 n12 vb4 n9 vss ${nmos} ${width}
${prefix}2 n13 vb4 n8 vss ${nmos} ${width}
${prefix}3 vout1 vb1 n12 vss ${nmos} ${width}
${prefix}4 vout2 vb1 n13 vss ${nmos} ${width}
${prefix}5 n9 vout1 vss vss ${nmos} ${width}
${prefix}6 n8 vout2 vss vss ${nmos} ${width}
${prefix}7 vout1 vb2 n10 vdd ${pmos} ${mir}
${prefix}8 vout2 vb2 n11 vdd ${pmos} ${mir}
${prefix}9 n10 vb3 vdd vdd ${pmos} ${mir}
${prefix}10 n11 vb3 vdd vdd ${pmos} ${mir}
.ends port_at_0308
