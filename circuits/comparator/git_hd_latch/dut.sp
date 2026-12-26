* PMOS input latch with buffered reset and two output buffers
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_latch ip im rst op om vdd vss
${prefix}h0_0 h0_6 h0_7 vdd vdd ${pmos} ${width}
${prefix}h0_1 vdd h0_8 h0_7 vdd ${pmos} ${width}
${prefix}h0_2 vdd h0_6 clk vdd ${pmos} ${width}
${prefix}h0_3 h0_8 rst vdd vdd ${pmos} ${width}
${prefix}h0_4 h0_6 h0_7 vss vss ${nmos} ${width}
${prefix}h0_5 vss h0_8 h0_7 vss ${nmos} ${width}
${prefix}h0_6 vss h0_6 clk vss ${nmos} ${width}
${prefix}h0_7 h0_8 rst vss vss ${nmos} ${width}
Rt vdd bias 'rtk*1k'
${prefix}1 tail clk bias vdd ${pmos} ${width} M=4
${prefix}pin qp im tail vdd ${pmos} ${width} M=2
${prefix}ppull qp qm vss vss ${nmos} ${width}
${prefix}preset qp clk vss vss ${nmos} ${width} M=2
Rp qp vss 'rlk*1k'
Cp qp vss 'cff*1f'
${prefix}h15_0 vss h15_6 op vss ${nmos} ${width}
${prefix}h15_1 h15_6 qp vdd vdd ${pmos} ${width}
${prefix}h15_2 h15_6 qp vss vss ${nmos} ${width}
${prefix}h15_3 vdd h15_6 op vdd ${pmos} ${width}
${prefix}min qm ip tail vdd ${pmos} ${width} M=2
${prefix}mpull qm qp vss vss ${nmos} ${width}
${prefix}mreset qm clk vss vss ${nmos} ${width} M=2
Rm qm vss 'rlk*1k'
Cm qm vss 'cff*1f'
${prefix}h24_0 vss h24_6 om vss ${nmos} ${width}
${prefix}h24_1 h24_6 qm vdd vdd ${pmos} ${width}
${prefix}h24_2 h24_6 qm vss vss ${nmos} ${width}
${prefix}h24_3 vdd h24_6 om vdd ${pmos} ${width}
.ends git_hd_latch
