* Analog Circuits SKY130, analogtobi_1035. See docs/source-audit.md.
.subckt gap_at_1035 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}2 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n7 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n6 vss vss ${nmos} ${width}
${prefix}8 n6 n6 vss vss ${nmos} ${width}
${prefix}9 ib1 ib1 vss vss ${nmos} ${width}
${prefix}10 n8 ib1 vss vss ${nmos} ${width}
${prefix}11 n9 vin2 n8 vss ${nmos} ${width}
${prefix}12 n7 vin1 n8 vss ${nmos} ${width}
.ends gap_at_1035
