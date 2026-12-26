* Adapted from Analog Circuits SKY130. analogtobi_3329, clock. See docs/blocks.md.
.subckt blk_at_3329_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n9 n15 n12 vss ${nmos} ${width}
${prefix}3 n12 n10 vss vss ${nmos} ${width}
${prefix}4 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n10 vss vss ${nmos} ${width}
${prefix}7 n10 n10 vss vss ${nmos} ${width}
${prefix}8 n16 n11 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}11 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}12 n11 n11 vss vss ${nmos} ${width}
${prefix}13 n8 n11 vss vss ${nmos} ${width}
${prefix}14 n11 n8 vdd vdd ${pmos} ${mir}
R15 vdd n11 10k
R16 vdd n8 10k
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
.ends blk_at_3329_clock
