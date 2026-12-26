* Adapted from Analog Circuits SKY130. analogtobi_0930, core. See docs/blocks.md.
.subckt blk_at_0930 ib1 ib2 vdd vin1 vin2 vin3 vin4 vout1 vout2 vss
${prefix}1 ib2 vin1 ib1 vdd ${pmos} ${mir}
${prefix}2 ib2 vin2 ib1 vdd ${pmos} ${mir}
${prefix}3 ib2 vin3 ib1 vdd ${pmos} ${mir}
${prefix}4 ib2 vin4 ib1 vdd ${pmos} ${mir}
${prefix}5 vout1 ib2 vss vss ${nmos} ${width}
${prefix}6 vout2 ib2 vss vss ${nmos} ${width}
R7 vdd vout1 10k
R8 vdd vout2 10k
R9 n10 ib2 10k
R10 ib2 n11 10k
C11 n10 vout1 1p
C12 n11 vout2 1p
.ends blk_at_0930
