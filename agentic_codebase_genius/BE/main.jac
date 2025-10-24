
walker main_entry {
    has repo_url: str;
    can run entrypoint {
        report "Codebase Genius initialized!";
        if (repo_url == "") {
            report "Error: No repository URL provided.";
            exit;
        }
        spawn repo_mapper(repo_url=repo_url);
    }
}

walker repo_mapper {
    has repo_url: str;
    can run entrypoint {
        py_exec("from utils.git_utils import clone_repository, get_file_tree, summarize_readme");
        repo_path = py_call("clone_repository", repo_url);
        if (!repo_path) {
            report "Failed to clone repository.";
            exit;
        }
        report f"Repository cloned at {repo_path}";
        file_tree = py_call("get_file_tree", repo_path);
        readme_summary = py_call("summarize_readme", repo_path);
        report readme_summary;
        spawn code_analyzer(repo_path=repo_path);
    }
}

walker code_analyzer {
    has repo_path: str;
    can run entrypoint {
        py_exec("from utils.tree_sitter_utils import analyze_codebase");
        graph_data = py_call("analyze_codebase", repo_path);
        report "Code Context Graph (CCG) constructed!";
        spawn doc_genie(repo_path=repo_path, graph_data=graph_data);
    }
}

walker doc_genie {
    has repo_path: str;
    has graph_data: dict;
    can run entrypoint {
        py_exec("from utils.markdown_utils import generate_markdown");
        py_exec("from utils.diagram_utils import generate_diagram");
        doc_path = py_call("generate_markdown", repo_path, graph_data);
        py_call("generate_diagram", graph_data, repo_path);
        report f"Documentation generated: {doc_path}";
    }
}
