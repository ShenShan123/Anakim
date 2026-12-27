* Analog Circuits SKY130, analogtobi_0905. See docs/source-audit.md.
.subckt gap_at_0905 vcont1 vdd vin1 vout1 vss
${prefix}1 vout1 n6 vdd vdd ${pmos} ${mir}
${prefix}2 n5 n6 vdd vdd ${pmos} ${mir}
${prefix}3 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}4 n5 vin1 vss vss ${nmos} ${width}
${prefix}5 vout1 n5 vss vss ${nmos} ${width}
${prefix}6 vout1 vcont1 n5 vss ${nmos} ${width}
R7 n6 vss 10k
.ends gap_at_0905
