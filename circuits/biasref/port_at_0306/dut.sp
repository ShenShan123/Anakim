* Analog Circuits SKY130, analogtobi_0306. See docs/source-audit.md.
.subckt port_at_0306 ib1 ib2 vb1 vb2 vb3 vb4 vcm1 vdd vout1 vout2 vss
${prefix}1 n13 vb4 vss vss ${nmos} ${width}
${prefix}2 n14 vb4 vss vss ${nmos} ${width}
${prefix}3 vout1 vb1 n13 vss ${nmos} ${width}
${prefix}4 vout2 vb1 n14 vss ${nmos} ${width}
${prefix}5 vdd vout2 ib2 vss ${nmos} ${width}
${prefix}6 vdd vout1 ib1 vss ${nmos} ${width}
R7 ib2 vcm1 10k
R8 vcm1 ib1 10k
${prefix}9 vout1 vb2 n11 vdd ${pmos} ${mir}
${prefix}10 vout2 vb2 n12 vdd ${pmos} ${mir}
${prefix}11 n11 vb3 vdd vdd ${pmos} ${mir}
${prefix}12 n12 vb3 vdd vdd ${pmos} ${mir}
.ends port_at_0306
