* Adapted from Analog Circuits SKY130. analogtobi_2755, clock. See docs/blocks.md.
.subckt blk_at_2755_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}2 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}3 n17 n12 n13 n16 ${pmos} ${mir}
${prefix}4 n14 vss n13 n16 ${pmos} ${mir}
${prefix}5 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n17 vss vss ${nmos} ${width}
${prefix}7 n15 n14 vss vss ${nmos} ${width}
${prefix}8 n17 n17 vss vss ${nmos} ${width}
${prefix}9 n14 n14 vss vss ${nmos} ${width}
${prefix}10 n9 n10 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n10 vss vss ${nmos} ${width}
${prefix}13 n8 n10 vss vss ${nmos} ${width}
${prefix}14 n10 n8 vdd vdd ${pmos} ${mir}
R15 vdd n10 10k
R16 vdd n8 10k
${prefix}17 vin1 n18 n11 vss ${nmos} ${width}
${prefix}18 n11 n19 n12 vss ${nmos} ${width}
C19 n12 vout1 1p
C20 n11 vss 1p
${prefix}21 vss n6 n18 vss ${nmos} ${width}
${prefix}22 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n6 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n6 n18 vdd ${pmos} ${mir}
${prefix}25 vss n7 n19 vss ${nmos} ${width}
${prefix}26 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n7 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n7 n19 vdd ${pmos} ${mir}
.ends blk_at_2755_clock
