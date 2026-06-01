/* global d3, electronAPI */

let currentAst = null;
let svg = null;
let g = null;
let root = null;
let nodeId = 0;

function toHierarchy(node, label = 'AST') {
  if (node === null || node === undefined) {
    return { name: `${label}: null` };
  }

  if (Array.isArray(node)) {
    return {
      name: `${label} [${node.length}]`,
      children: node.map((child, index) => toHierarchy(child, `[${index}]`)),
    };
  }

  if (typeof node === 'object') {
    const nodeType = node.type ? String(node.type) : label;
    const children = [];
    Object.entries(node).forEach(([key, value]) => {
      if (key === 'type') return;
      if (value === undefined) return;
      if (typeof value === 'object' && value !== null) {
        children.push(toHierarchy(value, key));
      } else {
        children.push({ name: `${key}: ${String(value)}` });
      }
    });
    return { name: nodeType, children: children.length ? children : undefined };
  }

  return { name: `${label}: ${String(node)}` };
}

function renderAst(ast) {
  currentAst = ast;
  const container = document.getElementById('tree');
  d3.select(container).selectAll('*').remove();
  container.innerHTML = '';
  nodeId = 0;

  const width = container.clientWidth;
  const height = container.clientHeight;

  svg = d3.select(container)
    .append('svg')
    .attr('width', width)
    .attr('height', height)
    .attr('viewBox', [0, 0, width, height]);

  g = svg.append('g').attr('transform', 'translate(40,40)');

  const hierarchy = d3.hierarchy(toHierarchy(ast));
  root = hierarchy;
  root.x0 = height / 2;
  root.y0 = 0;

  actualizar(root);
}

function actualizar(source) {
  const width = document.getElementById('tree').clientWidth;
  const height = document.getElementById('tree').clientHeight;
  const treeLayout = d3.tree().nodeSize([24, 180]);

  const nodes = root.descendants();
  const links = root.links();

  treeLayout(root);

  let left = root;
  let right = root;
  root.eachBefore((node) => {
    if (node.x < left.x) left = node;
    if (node.x > right.x) right = node;
  });

  const dx = right.x - left.x + 80;
  const dy = Math.max(300, root.height * 180 + 120);

  svg.transition().duration(300).attr('viewBox', [0, left.x - 40, width, dx]);

  const node = g.selectAll('g.node').data(nodes, (d) => d.id || (d.id = ++nodeId));

  const nodeEnter = node.enter().append('g')
    .attr('class', 'node')
    .attr('transform', () => `translate(${source.y0},${source.x0})`)
    .on('click', (_event, d) => {
      if (d.children) {
        d._children = d.children;
        d.children = null;
      } else {
        d.children = d._children;
        d._children = null;
      }
      actualizar(d);
    });

  nodeEnter.append('circle').attr('r', 6);

  nodeEnter.append('text')
    .attr('dy', '0.32em')
    .attr('x', (d) => (d.children || d._children ? -12 : 12))
    .attr('text-anchor', (d) => (d.children || d._children ? 'end' : 'start'))
    .text((d) => d.data.name);

  const nodeUpdate = nodeEnter.merge(node);

  nodeUpdate.transition().duration(300)
    .attr('transform', (d) => `translate(${d.y},${d.x})`);

  node.exit().transition().duration(300)
    .attr('transform', () => `translate(${source.y},${source.x})`)
    .remove();

  const link = g.selectAll('path.link').data(links, (d) => d.target.id);

  const diagonal = d3.linkHorizontal().x((d) => d.y).y((d) => d.x);

  link.enter().insert('path', 'g')
    .attr('class', 'link')
    .attr('d', () => {
      const o = { x: source.x0, y: source.y0 };
      return diagonal({ source: o, target: o });
    })
    .merge(link)
    .transition().duration(300)
    .attr('d', diagonal);

  link.exit().transition().duration(300)
    .attr('d', () => {
      const o = { x: source.x, y: source.y };
      return diagonal({ source: o, target: o });
    })
    .remove();

  root.eachBefore((d) => {
    d.x0 = d.x;
    d.y0 = d.y;
  });
}

window.addEventListener('resize', () => {
  if (currentAst) {
    renderAst(currentAst);
  }
});

window.electronAPI.onAstData((ast) => {
  renderAst(ast);
});
