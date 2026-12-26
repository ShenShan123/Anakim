* Adapted from Analog Circuits SKY130. analogtobi_3290, clock. See docs/blocks.md.
.subckt blk_at_3290_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}3 n17 n16 n11 n15 ${pmos} ${mir}
${prefix}4 n12 vss n11 n15 ${pmos} ${mir}
${prefix}5 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n17 vss vss ${nmos} ${width}
${prefix}7 n13 n12 vss vss ${nmos} ${width}
${prefix}8 n17 n17 vss vss ${nmos} ${width}
${prefix}9 n12 n12 vss vss ${nmos} ${width}
${prefix}10 n9 n10 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
R12 n8 vss 10k
R13 vdd n10 10k
${prefix}14 n10 n10 n8 vss ${nmos} ${width}
${prefix}15 vin1 n18 n14 vss ${nmos} ${width}
${prefix}16 n15 n19 n16 vss ${nmos} ${width}
${prefix}17 n15 n18 vss vss ${nmos} ${width}
${prefix}18 n14 n19 vss vss ${nmos} ${width}
C19 n16 vout1 1p
C20 n15 n14 1p
${prefix}21 vss n6 n18 vss ${nmos} ${width}
${prefix}22 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n6 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n6 n18 vdd ${pmos} ${mir}
${prefix}25 vss n7 n19 vss ${nmos} ${width}
${prefix}26 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n7 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n7 n19 vdd ${pmos} ${mir}
.ends blk_at_3290_clock
