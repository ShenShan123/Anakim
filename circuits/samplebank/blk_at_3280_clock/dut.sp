* Adapted from Analog Circuits SKY130. analogtobi_3280, clock. See docs/blocks.md.
.subckt blk_at_3280_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}3 n16 n15 n10 n14 ${pmos} ${mir}
${prefix}4 n11 vss n10 n14 ${pmos} ${mir}
${prefix}5 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n16 vss vss ${nmos} ${width}
${prefix}7 n12 n11 vss vss ${nmos} ${width}
${prefix}8 n16 n16 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 n8 n9 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
R12 vdd n9 10k
${prefix}13 n16 n9 vss vss ${nmos} ${width}
${prefix}14 n9 n9 vss vss ${nmos} ${width}
${prefix}15 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}16 n9 n16 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n17 n13 vss ${nmos} ${width}
${prefix}18 n14 n18 n15 vss ${nmos} ${width}
${prefix}19 n14 n17 vss vss ${nmos} ${width}
${prefix}20 n13 n18 vss vss ${nmos} ${width}
C21 n15 vout1 1p
C22 n14 n13 1p
${prefix}23 vss n6 n17 vss ${nmos} ${width}
${prefix}24 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n6 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n6 n17 vdd ${pmos} ${mir}
${prefix}27 vss n7 n18 vss ${nmos} ${width}
${prefix}28 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n7 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n7 n18 vdd ${pmos} ${mir}
.ends blk_at_3280_clock
