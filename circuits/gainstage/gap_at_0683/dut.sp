* Analog Circuits SKY130, analogtobi_0683. See docs/source-audit.md.
.subckt gap_at_0683 ib1 ib2 vdd vin1 vout1 vss
${prefix}1 vout1 ib1 n7 vss ${nmos} ${width}
${prefix}2 n7 vin1 vss vss ${nmos} ${width}
${prefix}3 n6 n6 vss vss ${nmos} ${width}
${prefix}4 ib1 ib1 n6 vss ${nmos} ${width}
${prefix}5 vdd vdd vdd vdd ${pmos} ${mir}
${prefix}6 vdd vdd vdd vdd ${pmos} ${mir}
${prefix}7 ib2 ib2 vdd vdd ${pmos} ${mir}
${prefix}8 vout1 ib2 vdd vdd ${pmos} ${mir}
.ends gap_at_0683
