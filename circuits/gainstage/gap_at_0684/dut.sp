* Analog Circuits SKY130, analogtobi_0684. See docs/source-audit.md.
.subckt gap_at_0684 ib1 ib2 vdd vin1 vout1 vss
${prefix}1 ib1 ib1 n6 vss ${nmos} ${width}
${prefix}2 n6 n6 vss vss ${nmos} ${width}
${prefix}3 n7 n6 vss vss ${nmos} ${width}
${prefix}4 vout1 ib1 n7 vss ${nmos} ${width}
${prefix}5 vout1 ib2 vdd vdd ${pmos} ${mir}
${prefix}6 ib2 ib2 vdd vdd ${pmos} ${mir}
${prefix}7 vdd vin1 vdd vdd ${pmos} ${mir}
${prefix}8 vdd vdd vdd vdd ${pmos} ${mir}
.ends gap_at_0684
