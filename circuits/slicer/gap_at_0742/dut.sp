* Analog Circuits SKY130, analogtobi_0742. See docs/source-audit.md.
.subckt gap_at_0742 ib1 ib2 vclk1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n13 vclk1 vss vss ${nmos} ${width}
${prefix}2 n12 vclk1 vss vss ${nmos} ${width}
${prefix}3 vout1 n12 vss vss ${nmos} ${width}
${prefix}4 vout2 n13 vss vss ${nmos} ${width}
${prefix}5 n13 n12 vss vss ${nmos} ${width}
${prefix}6 n12 n13 vss vss ${nmos} ${width}
${prefix}7 n10 vin2 ib1 vss ${nmos} ${width}
${prefix}8 n9 vin1 ib1 vss ${nmos} ${width}
${prefix}9 n12 n12 vss vss ${nmos} ${width}
${prefix}10 n13 n13 vss vss ${nmos} ${width}
${prefix}11 n11 vclk1 vdd vdd ${pmos} ${mir}
${prefix}12 ib2 n11 vdd vdd ${pmos} ${mir}
${prefix}13 vout2 n11 vdd vdd ${pmos} ${mir}
${prefix}14 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}16 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}17 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}18 n10 n10 vdd vdd ${pmos} ${mir}
R19 vdd vout2 10k
R20 vdd vout1 10k
.ends gap_at_0742
