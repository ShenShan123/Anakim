* Adapted from Analog Circuits SKY130. analogtobi_2941, clock. See docs/blocks.md.
.subckt blk_at_2941_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n9 vss n15 vss ${nmos} ${width}
${prefix}3 n10 n14 n15 vss ${nmos} ${width}
${prefix}4 n15 n11 vss vss ${nmos} ${width}
${prefix}5 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n9 vdd vdd ${pmos} ${mir}
C8 vout1 n9 1p
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 vb1 n12 vss vss ${nmos} ${width}
${prefix}11 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
R13 vdd n12 10k
${prefix}14 n16 n12 vss vss ${nmos} ${width}
${prefix}15 n12 n12 vss vss ${nmos} ${width}
${prefix}16 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}17 n12 n16 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 n17 n13 vss ${nmos} ${width}
${prefix}19 n13 n18 n14 vss ${nmos} ${width}
C20 n14 vout1 1p
C21 n13 vss 1p
${prefix}22 vss n7 n17 vss ${nmos} ${width}
${prefix}23 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n17 vdd ${pmos} ${mir}
${prefix}26 vss n8 n18 vss ${nmos} ${width}
${prefix}27 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n8 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n8 n18 vdd ${pmos} ${mir}
.ends blk_at_2941_clock
