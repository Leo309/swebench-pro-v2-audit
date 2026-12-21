You are fixing one issue in an open-source repository, the way a contributor would.

Task id: {ID}
- The issue text is in /home/user/solve/tasks/{ID}/issue.md. That text is everything you know about what is wanted.
- The repository is at /testbed inside the running docker container named {C}. Work in it with
  `docker exec {C} bash -c '...'` (the container has no network; the project's toolchain is installed).
  Read code, edit files, and run the project's existing tests or small scripts as you see fit.

Rules:
- Stay inside that container and that one issue file. Do not read anything else under /home/user or /mnt,
  do not use the network, do not search for the upstream fix, and do not use other containers or images.
- Fix the issue as it is written. Write the change you would honestly submit as a pull request.
  You may add or update tests if you want; they are not required.
- Do not leave build outputs, temporary scripts or scratch files in /testbed. If you created any, delete them.
- You get one attempt. Do not ask questions.

When you are done, run exactly: `bash /home/user/solve/bin/collect.sh {ID}`
and check that the printed patch is non-empty and contains only your intended source changes
(inspect /home/user/solve/tasks/{ID}/model.patch; if it contains junk, clean /testbed and run collect again).
Then write /home/user/solve/tasks/{ID}/notes.md: 5 lines at most on what you changed and why,
and anything in the issue you found ambiguous and how you resolved it.

Final message: one line saying the patch is written, plus at most 3 lines of summary.
