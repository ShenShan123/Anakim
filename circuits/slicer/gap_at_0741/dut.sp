* Analog Circuits SKY130, analogtobi_0741. See docs/source-audit.md.
.subckt gap_at_0741 ib1 vclk2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}2 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}3 vout2 n11 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n10 vdd vss vss ${nmos} ${width}
${prefix}6 n9 vclk2 vss vss ${nmos} ${width}
${prefix}7 n11 vin2 ib1 vss ${nmos} ${width}
${prefix}8 n8 vin1 ib1 vss ${nmos} ${width}
${prefix}9 vout2 vout2 n9 vss ${nmos} ${width}
${prefix}10 vout1 vout1 n9 vss ${nmos} ${width}
${prefix}11 vout2 vout1 n10 vss ${nmos} ${width}
${prefix}12 vout1 vout2 n10 vss ${nmos} ${width}
.ends gap_at_0741
