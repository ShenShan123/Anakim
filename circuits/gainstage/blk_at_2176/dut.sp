* Adapted from Analog Circuits SKY130. analogtobi_2176, core. See docs/blocks.md.
.subckt blk_at_2176 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n10 vss ${nmos} ${width}
${prefix}2 n11 vin2 n10 vss ${nmos} ${width}
${prefix}3 n10 vb1 vss vss ${nmos} ${width}
${prefix}4 n11 n8 n7 vdd ${pmos} ${mir}
${prefix}5 vout1 n8 n6 vdd ${pmos} ${mir}
${prefix}6 n6 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n7 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n8 n9 vss vss ${nmos} ${width}
${prefix}9 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 n12 vdd ${pmos} ${mir}
R11 vdd n9 10k
${prefix}12 n13 n9 vss vss ${nmos} ${width}
${prefix}13 n9 n9 vss vss ${nmos} ${width}
${prefix}14 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n9 n13 vdd vdd ${pmos} ${mir}
.ends blk_at_2176
