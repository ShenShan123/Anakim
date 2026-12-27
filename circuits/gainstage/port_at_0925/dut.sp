* Analog Circuits SKY130, analogtobi_0925. See docs/source-audit.md.
.subckt port_at_0925 vb1 vb102 vcm1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}2 vout2 vb1 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n12 vb102 vss vss ${nmos} ${width}
${prefix}5 n12 vcm1 vss vss ${nmos} ${width}
${prefix}6 n11 n11 n12 vss ${nmos} ${width}
${prefix}7 n9 vout2 vss vss ${nmos} ${width}
${prefix}8 n9 vout1 vss vss ${nmos} ${width}
${prefix}9 n10 n11 n9 vss ${nmos} ${width}
${prefix}10 vout2 vin2 n10 vss ${nmos} ${width}
${prefix}11 vout1 vin1 n10 vss ${nmos} ${width}
.ends port_at_0925
