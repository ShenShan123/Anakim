* Analog Circuits SKY130, analogtobi_0740. See docs/source-audit.md.
.subckt gap_at_0740 vclk1 vdd vin1 vin2 vout1 vout2 vref1 vref2 vss
${prefix}1 vout1 vclk1 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 vout2 vdd vdd ${pmos} ${mir}
${prefix}3 vout2 vclk1 vdd vdd ${pmos} ${mir}
${prefix}4 vout2 vout1 vdd vdd ${pmos} ${mir}
${prefix}5 n12 vin2 vss vss ${nmos} ${width}
${prefix}6 n12 vref2 vss vss ${nmos} ${width}
${prefix}7 vout1 vclk1 n10 vss ${nmos} ${width}
${prefix}8 n10 vout2 n12 vss ${nmos} ${width}
${prefix}9 n9 vin1 vss vss ${nmos} ${width}
${prefix}10 n9 vref1 vss vss ${nmos} ${width}
${prefix}11 vout2 vclk1 n11 vss ${nmos} ${width}
${prefix}12 n11 vout1 n9 vss ${nmos} ${width}
.ends gap_at_0740
