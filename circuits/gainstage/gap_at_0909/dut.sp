* Analog Circuits SKY130, analogtobi_0909. See docs/source-audit.md.
.subckt gap_at_0909 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 n8 vin2 n7 vdd ${pmos} ${mir}
${prefix}2 n6 vin1 n7 vdd ${pmos} ${mir}
${prefix}3 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 ib1 vdd vdd ${pmos} ${mir}
${prefix}5 n7 ib1 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n8 vss vss ${nmos} ${width}
${prefix}7 n8 n6 vss vss ${nmos} ${width}
${prefix}8 n6 n6 vss vss ${nmos} ${width}
R9 n9 n8 10k
C10 vout1 vss 1p
C11 vout1 n9 1p
.ends gap_at_0909
