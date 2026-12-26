* Adapted from Analog Circuits SKY130. analogtobi_2803, clock. See docs/blocks.md.
.subckt blk_at_2803_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n8 n12 n13 vss ${nmos} ${width}
${prefix}3 n13 n9 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n9 vss vss ${nmos} ${width}
${prefix}7 n9 n9 vss vss ${nmos} ${width}
${prefix}8 n15 n10 vss vss ${nmos} ${width}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n15 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n15 vdd vdd ${pmos} ${mir}
R12 vdd n10 10k
${prefix}13 n14 n10 vss vss ${nmos} ${width}
${prefix}14 n10 n10 vss vss ${nmos} ${width}
${prefix}15 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n16 n11 vss ${nmos} ${width}
${prefix}18 n11 n17 n12 vss ${nmos} ${width}
C19 n12 vout1 1p
C20 n11 vss 1p
${prefix}21 vss n6 n16 vss ${nmos} ${width}
${prefix}22 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n6 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n6 n16 vdd ${pmos} ${mir}
${prefix}25 vss n7 n17 vss ${nmos} ${width}
${prefix}26 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n7 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n7 n17 vdd ${pmos} ${mir}
.ends blk_at_2803_clock
