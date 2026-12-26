* Adapted from Analog Circuits SKY130. analogtobi_3215, clock. See docs/blocks.md.
.subckt blk_at_3215_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n17 n17 vss vss ${nmos} ${width}
${prefix}2 vout1 n17 vss vss ${nmos} ${width}
${prefix}3 n12 vss n11 vss ${nmos} ${width}
${prefix}4 n10 n15 n11 vss ${nmos} ${width}
${prefix}5 n11 n8 vss vss ${nmos} ${width}
${prefix}6 n17 n10 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n9 vdd vdd ${pmos} ${mir}
R12 vdd n16 10k
R13 n9 vss 10k
${prefix}14 n9 n9 n16 vdd ${pmos} ${mir}
${prefix}15 vin1 n18 n13 vss ${nmos} ${width}
${prefix}16 n14 n19 n15 vss ${nmos} ${width}
${prefix}17 n14 n18 vss vss ${nmos} ${width}
${prefix}18 n13 n19 vss vss ${nmos} ${width}
C19 n15 vout1 1p
C20 n14 n13 1p
${prefix}21 vss n6 n18 vss ${nmos} ${width}
${prefix}22 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n6 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n6 n18 vdd ${pmos} ${mir}
${prefix}25 vss n7 n19 vss ${nmos} ${width}
${prefix}26 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n7 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n7 n19 vdd ${pmos} ${mir}
.ends blk_at_3215_clock
