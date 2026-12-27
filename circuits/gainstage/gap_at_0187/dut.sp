* Analog Circuits SKY130, analogtobi_0187. See docs/source-audit.md.
.subckt gap_at_0187 ib1 ib2 vb1 vdd vin1 vout1 vss
${prefix}1 ib2 n7 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}3 ib1 ib1 vss vss ${nmos} ${width}
${prefix}4 vin1 ib1 vss vss ${nmos} ${width}
${prefix}5 vout1 vb1 vin1 vss ${nmos} ${width}
C6 ib1 vss 1p
C7 n7 vss 1p
.ends gap_at_0187
