* Adapted from Analog Circuits SKY130. analogtobi_2726, clock. See docs/blocks.md.
.subckt blk_at_2726_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 vout1 n16 vss vss ${nmos} ${width}
${prefix}3 n14 vss n13 vss ${nmos} ${width}
${prefix}4 n11 n12 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n15 vss vss ${nmos} ${width}
${prefix}12 n15 n15 vss vss ${nmos} ${width}
${prefix}13 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n15 n10 vdd vdd ${pmos} ${mir}
R16 vdd n15 10k
R17 n10 vss 10k
${prefix}18 n10 n10 n15 vdd ${pmos} ${mir}
${prefix}19 vin1 n17 n11 vss ${nmos} ${width}
${prefix}20 n11 n18 n12 vss ${nmos} ${width}
C21 n12 vout1 1p
C22 n11 vss 1p
${prefix}23 vss n7 n17 vss ${nmos} ${width}
${prefix}24 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n17 vdd ${pmos} ${mir}
${prefix}27 vss n8 n18 vss ${nmos} ${width}
${prefix}28 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n8 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n8 n18 vdd ${pmos} ${mir}
.ends blk_at_2726_clock
